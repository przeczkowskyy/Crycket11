--!native
--!optimize 2
-- STRZAŁ „MECHA MEOW”: kabina wyrasta wokół kotka spod ziemi, z góry zlatują części wielkiego robota i jedna po drugiej wskakują na miejsce (klik, klik, klik, klik, TRZASK), robot ryczy,
-- bierze ciężki zamach i kopie piłkę, odpala dysze, dogania ją w locie i dobija pięścią prosto w obronę. Siłowanie: pcha pięścią, dysze na plecach ryczą.
-- Gol: odchyla się, łup, piłka wybucha w bramce klockowymi promieniami, a robot jednym susem staje przed nią z pięścią w górze i ryczy razem z kotkiem.
-- Obrona: robot rozlatuje się na części, kabina siada z boku, głowa spada na nią krzywo z krzyżykami w oczach i obrażony kotek kica w niej do domu.
-- Robot: Mech.luau i modele/skille/mech.py, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK i odjazd kamery.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Mech = require(script.Parent.Mech)
local StylObrony = require(script.Parent.StylObrony)
local gladko, udzial, wyjscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
-- 1 biel, 2 krem, 3 jasne złoto, 4 złoto, 5 pomarańcz, 6 czerwień, 7 błękit, 8–10 pył i gruz (jasny, średni, cień), 11 stal
local TONY = { RGB(255, 255, 250), RGB(255, 240, 200), RGB(255, 218, 112), RGB(255, 184, 48), RGB(255, 134, 34), RGB(236, 70, 34), RGB(120, 232, 255), RGB(236, 228, 246), RGB(198, 188, 222), RGB(148, 138, 188), RGB(206, 208, 230) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, T, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local KLIK, CIOS, START, LADUJE = Mech.KLIK, Mech.CIOS, Mech.START, Mech.LADUJE
local K = Mech.K

---------------------------------------------------------------- piłka
local function skoki(y, vy, g, r, cz, odb)
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.75 }, { TE + 0.28, 2.20 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 13.95, WRACA
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- podskakuje od każdego trzasku
		local h = 0
		for _, k in KLIK do h += (if k == KLIK.Glowa then 0.55 else 0.22) * abs(sin(pi * udzial(k, k + 0.30, t))) end
		return V3(B0.X, mix(RP, B0.Y, gladko(2.7, U1, t)) + h, B0.Z)
	elseif t <= KON then
		local q = Mech.scena(Mech.pilka(Mech.xpilki(t)))
		return V3(q.X, mix(B0.Y - RP, 0, gladko(U1, U1 + 0.2, t)) + q.Y, q.Z)
	elseif t <= PCHA then
		return PK + BX * (0.040 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.08 * sin(t * 21) + 0.14 * Mech.zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.15) + Y * (0.7 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.2 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.4 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { 3.5, 7 }, { CIOS, 14 }, { KON, 21 }, { PCHA, 25 }, { TE, 31 }, { TE + 0.25, 33 }, { TE + 1.4, 32 }, { TE + 2.3, 10 * pi }, { NIES0, 10 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { U1, 0 }, { 3.5, 7 }, { CIOS, 14 }, { KON, 21 }, { PCHA, 23 }, { Czas.LAP, 25 }, { Czas.RZUT, 25 }, { WRACA, 30 }, { 15.7, 10 * pi }, { D, 10 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { Mech.KABINA, 0.08 }, { KLIK.NogaB, 0.12 }, { KLIK.NogaD, 0.12 }, { KLIK.RekaB, 0.14 }, { KLIK.RekaD, 0.14 }, { KLIK.Glowa, 0.34 }, { 2.90, 0.08 }, { U1, 0.42 }, { START, 0.14 }, { CIOS, 0.38 }, { LADUJE, 0.18 }, { KON, 0.52 } }
for _, s in Mech.PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.11 }) end
for _, w in if GOL then { { PCHA, 0.46 }, { TE + 0.02, 0.55 }, { Mech.SKOK1, 0.42 } } else { { PCHA, 0.36 }, { Mech.ROZPAD + 0.62, 0.22 }, { Mech.CZAPA, 0.20 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: z przodu i z dołu, widać kotka w kabinie → bok, kopnięcie i pogoń za piłką → bok bramki
local function obroc(v, a) return v * cos(a) + v:Cross(Y) * sin(a) end -- kierunek poziomy obrócony o a w prawo
local function kat(a, b) return math.atan2(a.X * b.Z - a.Z * b.X, a:Dot(b)) end -- o ile w prawo trzeba obrócić a, żeby dostać b
function M.ujecie(t, cf, pil, pol)
	local w0 = gladko(0.28, 0.60, t)
	if w0 <= 0 then return cf end
	local w = StylObrony.odjazd or 0.6
	local d, str = Mech.D, Mech.STR
	-- 1. składanie: robot w wolnej prawej części kadru
	local cel = Mech.DOM + Y * mix(4.2, 8.9, gladko(0.60, 1.10, t))
	local bok = if str > 0 then 146 else 126 -- robot stoi z prawej strony kadru, więc z lewej strony toru trzeba zajść go mocniej od przodu
	local yaw, dl, h = -str * rad(mix(bok, bok - 8, gladko(1.1, 2.6, t)) * gladko(0.40, 1.00, t)), mix(19, 30, gladko(0.45, 1.05, t)), mix(2.5, -4.2, gladko(0.5, 1.2, t))
	local fx = 0.205 * gladko(0.45, 0.95, t) -- o ile szerokości kadru w prawo od środka stoi to, na co patrzymy
	-- 2. kopnięcie i pogoń
	local w1, w2 = gladko(2.66, 3.22, t), gladko(4.05, KON - 0.04, t)
	if w1 > 0 then
		local tt = min(t, KON)
		local G = Mech.grunt(tt)
		local p = Mech.pilka(Mech.xpilki(max(U1, tt)))
		local sr = (G.Position + G.LookVector * 1.5):Lerp(p * POZIOM, 0.5)
		local yaw2 = kat(d, G.LookVector) - str * rad(mix(104, 78, gladko(3.6, 4.5, t)))
		cel, yaw, dl, h = cel:Lerp(sr + Y * 8.0, w1), mix(yaw, yaw2, w1), mix(dl, 31.5, w1), mix(h, -1.8, w1)
		fx = mix(fx, -0.17, gladko(2.80, 3.36, t)) -- z prawej wjeżdża plansza bramkarza
	end
	-- 3. pod bramką
	if w2 > 0 then
		local do_ = -Mech.KAM
		local kon = gladko(PEK + 0.1, PCHA + 0.50, t)
		local cel3 = Mech.KP - Mech.PRAWO * (str * 2.6) + Y * (7.8 + 0.8 * w)
		if GOL then cel3 = cel3:Lerp(BRAMA.Position * POZIOM + Mech.PRAWO * 1.4 + Y * 8.4, kon) else cel3 = cel3:Lerp(Mech.KP - Mech.PRAWO * (str * 2.2) + Y * (if str > 0 then 9.8 else 8.2), kon) end
		cel, yaw, dl, h = cel:Lerp(cel3, gladko(4.35, KON + 0.25, t)), mix(yaw, kat(d, do_), w2), mix(dl, mix(29.5 + 2.5 * w, if GOL then 37 else 31, kon), w2), mix(h, if GOL then mix(0.2, -2.6, kon) else 0.8, w2)
		fx *= 1 - gladko(4.55, KON + 0.2, t)
	end
	local v = obroc(d, yaw)
	cel -= v:Cross(Y) * (fx * 2 * pol * dl)
	local poz = cel - v * dl + Y * h
	return cf:Lerp(CFrame.lookAt(poz, cel), w0)
end
M.miejsce = Mech.miejsce

---------------------------------------------------------------- budowa
local OS = CFrame.lookAlong(ZERO, U.F)
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.m = Mech.nowy(dom)
	s.kl = Mix.roj(dom, 80, TONY, { obr = OS }) -- pył, gruz, iskry po trzaskach (zwykłe klocki)
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.roj = Mix.roj(dom, 100, TONY, { obr = OS }) -- energia: świeci
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 206, 130), 26, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	for _, r in { self.m, self.kl, self.roj } do r:schowaj() end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- efekty
function M:_klab(n, p, Ro, x, ziarno) -- pył: dużo średnich kostek
	if x <= 0 or x >= 1 then return end
	local kl = self.kl
	kl:grupa(p, KAT(0, 0.8 * ziarno, 0))
	local q = Ro * (0.40 + 0.60 * wyjscie(x, 3))
	for i = 1, n do
		local a, b, d = los(i, ziarno), los(i, ziarno + 1.7), Mix.kula(i, n)
		local g = 0.50 * Ro * (0.55 + 0.7 * a) * gladko(-0.05, 0.20 + 0.1 * b, x) * (1 - gladko(0.35 + 0.35 * b, 1, x))
		local r = p + d * V3(q, 0.6 * q, q) * (0.55 + 0.5 * b) + Y * (0.5 * Ro * x)
		if r.Y > 0.1 then kl:kostka(r, min(1.2, g), if d.Y > 0.2 then 8 elseif d.Y > -0.45 then 9 else 10) end
	end
end
function M:_tupniecie(p, e, moc, ziarno, n) -- pył rozchodzi się po ziemi wokół stóp i zostaje trochę gruzu
	if e <= 0 or e > 0.9 then return end
	local kl = self.kl
	kl:grupa(p, KAT(0, ziarno, 0))
	for i = 1, n do
		local a = 2 * pi * (i + 0.6 * los(i, ziarno)) / n
		local r = moc * (0.9 + 1.5 * wyjscie(min(1, e / 0.6), 3) * (0.7 + 0.5 * los(i, ziarno + 1)))
		local g = (0.55 + 0.5 * los(i, ziarno + 2)) * min(1, moc / 2.6) * gladko(0, 0.05, e) * (1 - gladko(0.35 + 0.3 * los(i, ziarno + 3), 0.9, e))
		local h = 1.6 * moc / 2.6 * sin(pi * min(1, e / 0.55)) * los(i, ziarno + 4)
		if g > 0.03 then kl:kostka(p + V3(cos(a) * r, 0.35 * g + h, sin(a) * r), g, 8 + i % 3) end
	end
end
function M:_skladanie(t)
	local roj, m = self.roj, self.m
	local dom = Mech.DOM
	-- krąg i słup światła
	local s = gladko(0.40, 0.56, t) * (1 - gladko(2.36, 2.62, t))
	if s > 0.03 then
		Mix.pierscien(roj, 20, CF(dom + Y * 0.12), 4.6 + 0.25 * sin(7 * t), V3(1.25, 0.20, 0.75) * s, function(_, i) return if i % 3 == 0 then 2 else 4 end, { faza = 0.6 * t, kat = 3 })
		if m.R and t > 0.9 then
			local gora = m.R.Tulow.Position.Y - 1.2
			for i = 1, 8 do -- kostki biegną w górę słupem pod kabiną
				local x = (1.4 * t + i / 8) % 1
				local a = 2.4 * i
				local p = dom + V3(1.5 * cos(a), 0.2 + max(0.4, gora) * x, 1.5 * sin(a))
				roj:grupa(p)
				roj:kostka(p, V3(0.55, 1.1, 0.55) * s * (1 - 0.5 * x), if i % 2 == 0 then 3 else 4)
			end
		end
	end
	-- smugi nad zlatującymi częściami
	if m.R and t > 0.6 and t < 1.1 then
		for i, n in { "Glowa", "RamieP", "RamieL", "GolenP", "GolenL" } do
			local c = m.R[n]
			local g = gladko(0.60, 0.66, t) * (1 - gladko(0.86, 1.04, t))
			if c and g > 0.05 then
				for k = -1, 1, 2 do
					local p = c.Position + Mech.PRAWO * (k * 1.1) + Y * (3.4 + 1.2 * los(i, k + 3))
					roj:grupa(p)
					roj:kostka(p, V3(0.26, 5.5 * g, 0.26), if k > 0 then 3 else 7)
				end
			end
		end
	end
	-- trzask przy każdym złożeniu
	for n, k in KLIK do
		local e = t - k
		if e > 0 and e < 0.75 and m.R then
			local duza = n == "Glowa"
			local z = if (n:sub(-1) == "B") == (Mech.STR > 0) then "P" else "L"
			local c = m.R[if duza then "Glowa" elseif n:sub(1, 4) == "Noga" then "Udo" .. z else "Ramie" .. z]
			local p = if duza then c * V3(0, -0.6, 0) else c.Position
			local q = min(1, e / 0.42)
			Mix.pierscien(roj, if duza then 22 else 10, if duza then CF(p) else CFrame.lookAlong(p, m.R.Tulow.RightVector) * KAT(pi / 2, 0, 0), mix(if duza then 2.6 else 0.8, if duza then 8.5 else 3.0, wyjscie(q, 3)), (if duza then 0.75 else 0.5) * (1 - gladko(0.35, 1, q)), function(_, i) return if i % 2 == 0 then 1 else (if duza then 4 else 7) end, { kat = 3 })
			Mix.wybuch(self.kl, if duza then 14 else 7, p, e, { zas = if duza then 5.5 else 3.2, zyc = 0.5, bok = if duza then 0.5 else 0.4, kier = Y * 1.5, ziarno = 10 * k, ton = { 1, 4, 11, 5 } })
		end
	end
	local e = t - KLIK.Glowa
	self:_tupniecie(dom, e, 2.6, 5, 16)
	self:_tupniecie(dom, t - Mech.WYSUW - 0.02, 2.4, 3, 14)
	-- ryk: kwadratowe fale z pyska
	for i = 0, 1 do
		e = (t - KLIK.Glowa - 0.12 - 0.12 * i) / 0.32
		if e > 0 and e < 1 and m.R then
			local g = m.R.Glowa
			local kier = g.LookVector
			Mix.pierscien(roj, 16, CFrame.lookAlong(g * V3(0, 3.5 * K, -9 * K) + kier * (2.0 + 6.0 * e), kier) * KAT(pi / 2, 0, 0), mix(1.6, 3.4, e), 0.52 * (1 - gladko(0.5, 1, e)), function(_, k) return if k % 2 == 0 then 7 else 1 end, { kat = 4 })
		end
	end
end
function M:_dysze(t) -- ogień z pleców i spod stóp
	local m = self.m
	if not m.R or (not GOL and t > Mech.ROZPAD) then return end
	local lot = gladko(START - 0.04, START + 0.05, t) * (1 - gladko(LADUJE - 0.12, LADUJE, t))
	local pcha = gladko(LADUJE, KON, t) * (1 - gladko(PCHA - 0.7, PCHA - 0.6, t)) * (0.35 + 0.65 * Mech.zryw(t))
	if GOL then pcha = max(pcha, 1.1 * gladko(PCHA - 0.14, PCHA - 0.04, t) * (1 - gladko(TE - 0.1, TE, t)), 0.9 * gladko(Mech.SKOK0 - 0.02, Mech.SKOK0 + 0.06, t) * (1 - gladko(Mech.SKOK1 - 0.14, Mech.SKOK1, t))) end
	local moc = max(lot, pcha)
	if moc > 0.05 then
		local T_ = m.R.Tulow
		for z = -1, 1, 2 do
			Mix.plomien(self.roj, 8, T_ * V3(z * 4.5 * K, 1.2 * K, 12 * K), T_:VectorToWorldSpace(V3(z * 0.12, -1, 0.35)), 5.6 * moc, 1.25, 2.6 * t, 5 + z, { 1, 3, 4, 5, 6 })
		end
	end
	if lot > 0.05 then
		for i, n in { "StopaP", "StopaL" } do
			local c = m.R[n]
			Mix.plomien(self.roj, 7, c * V3(0, -3 * K, 0), c:VectorToWorldSpace(V3(0, -1, 0.1)), 4.4 * lot, 1.1, 2.8 * t, 11 + i, { 1, 3, 4, 5, 6 })
		end
	end
end
function M:_smuga(t) -- złota spirala za piłką
	local s = gladko(U1, U1 + 0.05, t) * (1 - gladko(KON, KON + 0.18, t))
	if s < 0.03 then return end
	local roj = self.roj
	local x = Mech.xpilki(min(t, KON))
	for i = 1, 24 do
		do
			local y = x - (0.6 + 0.30 * i) / Mech.DL
			if y > 0 and y < x then
				local p = Mech.pilka(y)
				local kier = (Mech.pilka(y + 0.02) - p).Unit
				local bok = kier:Cross(Y).Unit
				local gora = bok:Cross(kier)
				local a = 0.43 * i - 15 * t
				local r = 1.45 + 0.05 * i
				local q = p + bok * (r * cos(a)) + gora * (r * sin(a))
				roj:grupa(q, CFrame.lookAlong(ZERO, kier))
				roj:kostka(q, V3(0.78, 0.78, 0.9) * s * (1 - 0.6 * i / 24), if i < 6 then 2 elseif i < 15 then 3 else 4)
			end
		end
	end
end
function M:_uderzenie(p, kier, t, t0, moc, nr) -- pierścień i odłamki
	local e = t - t0
	if e <= 0 or e > 0.95 then return end
	Mix.pierscien(self.roj, 18, CFrame.lookAlong(p, kier) * KAT(pi / 2, 0, 0), mix(0.8, 6.0 * moc, wyjscie(min(1, e / 0.45), 3)), 0.70 * (1 - gladko(0.35, 1, e / 0.45)), function(_, j) return ({ 1, 4, 5 })[j % 3 + 1] end, { kat = 3 })
	Mix.wybuch(self.kl, 14, p, e, { zas = 4.8 * moc, zyc = 0.75, bok = 0.48, kier = kier * -2 + Y * 1.8, ziarno = 3 + nr, ton = { 4, 5, 1, 11 } })
end
local PROM = 13
function M:_promienie(t) -- wybuch w bramce: klockowe promienie rozchodzą się w płaszczyźnie kadru, jasne w środku, czerwone na końcach
	local e = t - TE
	if e < 0 or e > 1.7 then return end
	local roj = self.roj
	local c = BRAMA * V3(HIT.X * 0.5, 3.6, 1.2)
	local pr = Mech.PRAWO
	for i = 1, PROM do
		local a = pi * (i - 1) / (PROM - 1) * 1.16 - 0.08 * pi
		local os = pr * cos(a) + Y * sin(a)
		local dl = (11.5 + 6.0 * los(i, 21)) * wyjscie(min(1, e / 0.34), 3)
		local ogon = 12 * gladko(0.30, 1.35 + 0.3 * los(i, 22), e) -- promień odrywa się od środka i odlatuje
		local ob = CFrame.fromMatrix(ZERO, os, pr:Cross(Y):Cross(os).Unit)
		for k = 1, 5 do
			local r = 1.6 + (dl - 1.6) * (k - 0.5) / 5 + ogon * (0.4 + 0.15 * k)
			local g = (2.15 - 0.22 * k) * (0.8 + 0.4 * los(i, k + 30)) * gladko(0, 0.06, e) * (1 - gladko(0.42 + 0.10 * k + 0.2 * los(i, 23), 0.95 + 0.12 * k, e))
			local p = c + os * r - Y * (1.6 * max(0, e - 0.5) ^ 2)
			if g > 0.05 and p.Y > 0.2 then
				roj:grupa(p, ob)
				roj:kostka(p, V3(g * 1.25, g, g), if k == 1 then 1 elseif k == 2 then 3 elseif k == 3 then 4 elseif k == 4 then 5 else 6)
			end
		end
	end
	local g = 5.0 * gladko(0, 0.05, e) * (1 - gladko(0.10, 0.45, e)) -- jasny środek
	if g > 0.05 then
		for i = 0, 1 do
			roj:grupa(c, KAT(0.6 * i, 0.8 * i, 3 * e))
			roj:kostka(c, g * (1 - 0.15 * i), 1 + i)
		end
	end
end
function M:_porazka(t)
	local m = self.m
	if not m.R then return end
	local e = t - Mech.ROZPAD
	if e < 0 then return end
	local a = m.R.Tulow.Position
	self:_tupniecie(Mech.VIS, e - 0.62, 2.8, 8, 16)
	local s = Mech.ROZPAD + 1.02 -- części znikają w obłoczkach
	for i, n in { "PrzedP", "PrzedL", "GolenP", "GolenL" } do
		local x = (t - s - 0.03 * i) / 0.6
		local c = m.R[n]
		if c and x > 0 and x < 1 then
			self:_klab(8, V3(c.Position.X, 1.4, c.Position.Z), 2.0, x, 60 + i)
		end
	end
	local q = t - Mech.CZAPA -- głowa spada na kabinę: gwiazdki krążą
	if q > 0 and q < 0.6 then Mix.wybuch(self.kl, 12, a + Y * 7.5, q, { zas = 4.4, zyc = 0.6, bok = 0.45, kier = Y * 1.2, ziarno = 31, ton = { 1, 4, 11, 7 } }) end
	local k = gladko(Mech.CZAPA + 0.05, Mech.CZAPA + 0.2, t) * (1 - gladko(Mech.JEDZIE - 0.1, Mech.JEDZIE + 0.1, t))
	if k > 0.03 then Mix.pierscien(self.roj, 6, CF(m.R.Glowa * V3(0, 19 * K, 0)) * KAT(0.15, 0, 0.12), 2.7, 0.55 * k, function(_, i) return if i % 2 == 0 then 4 else 7 end, { faza = 3.4 * t }) end
	for i = 0, 11 do -- dysze kaszlą: szare obłoczki przy każdym hopnięciu
		local te = if i < 4 then Mech.CZAPA + 0.3 + 0.18 * i else Mech.JEDZIE + (i - 4) * (Mech.WYSIADA - Mech.JEDZIE) / 8
		local x = (t - te) / 0.6
		if x > 0 and x < 1 then
			local c = Mech.tulow(te)
			self:_klab(6, c * V3((if i % 2 == 0 then 1 else -1) * 1.5, 0.2, 4.4) + Y * (0.8 * x), 1.1, x, 80 + i)
		end
	end
	local x = (t - Mech.WYSIADA + 0.05) / 0.55
	if x > 0 and x < 1 then self:_klab(18, Mech.DOM + Y * 3.4, 3.4, x, 95) end
end

function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.34 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.7 * gladko(0, 0.06, d2) * (1 - gladko(0.7, 1.9, d2)) else 0, TONY[4])
	roj:zacznij()
	kl:zacznij()
	local pil = L.P(r.p)
	L.naBoisku(function()
		local m = self.m
		m:ustaw(t)
		if t < 3.3 then self:_skladanie(t) end
		self:_dysze(t)
		self:_smuga(t)
		if t > U1 and t < 4.2 then
			self:_uderzenie(Mech.pilka(0), Mech.D, t, U1, 0.95, 1)
			self:_tupniecie(Mech.B, t - U1, 1.9, 21, 10)
			self:_tupniecie(Mech.DOM + Mech.D * 0.8, t - START, 2.6, 23, 14)
		end
		if t > CIOS then
			self:_uderzenie(Mech.pilka(Mech.xpilki(CIOS)), Mech.H, t, CIOS, 0.8, 2)
			self:_tupniecie(Mech.grunt(LADUJE).Position, t - LADUJE, 3.0, 25, 14)
		end
		-- siłowanie: iskry spod pięści
		local s = gladko(KON, KON + 0.1, t) * (1 - gladko(PCHA - 0.7, PCHA - 0.6, t)) * (0.45 + 0.55 * Mech.zryw(t))
		if s > 0.05 then
			for z = -1, 1, 2 do Mix.plomien(roj, 7, PK - Mech.H * 0.6, (-Mech.H * 0.4 + Mech.PRAWO * (0.25 * z) + Y * (0.6 + 0.3 * z)).Unit, 3.8 * s, 0.7, 2.6 * t, 40 + z, { 1, 3, 4, 5 }) end
		end
		if GOL then
			self:_promienie(t)
			self:_tupniecie(Mech.FIN.Position, t - Mech.SKOK1, 3.6, 27, 20)
			local x = (t - Mech.SKOK1) -- gruz przy stopach
			if x > 0 and t < Mech.ZNIKA + 0.3 then
				local g0 = min(1, x * 12) * (1 - gladko(Mech.ZNIKA - 0.1, Mech.ZNIKA + 0.3, t))
				for i = 1, 12 do
					local a = 2 * pi * i / 12 + 0.4 * los(i, 51)
					local g = (0.55 + 0.75 * los(i, 52)) * g0
					local p = Mech.FIN * V3((3.9 + 1.5 * los(i, 53)) * cos(a), 0.36 * g, (2.6 + 1.6 * los(i, 54)) * sin(a) - 0.6)
					kl:grupa(p, KAT(0.3 * los(i, 55), 5 * los(i, 56), 0.3 * los(i, 57)))
					if g > 0.03 then kl:kostka(p, g, 8 + i % 3) end
				end
			end
			for i = 0, 2 do
				local e = (t - Mech.ZNIKA - 0.06 * i) / 0.6
				self:_klab(14, Mech.FIN * V3(0, 3 + 4.5 * i, 0), 3.6, e, 70 + i)
			end
		else
			self:_porazka(t)
		end
	end)
	self:_uderzenie(PK, BZ + Y * 0.25, t, KON, 1.1, 3)
	self:_uderzenie(PK, -BZ + Y * 0.25, t, PCHA, 1.0, 4)
	roj:skoncz()
	kl:skoncz()
	local c = self.m.R and self.m.R.Tulow
	local wid = gladko(0.5, 1.0, t) * (1 - gladko((if GOL then Mech.ZNIKA else PCHA + 0.4), (if GOL then Mech.ZNIKA + 0.4 else PCHA + 0.9), t))
	self.lampaZ.CFrame = CF(if gol and d2 < 0.5 then BRAMA * V3(0, 4, 3) elseif c and wid > 0 then c * V3(0, 4, -8) else pil + Y * 2)
	local bs = 0.8 * wid
	for _, z in { { KLIK.Glowa, 0.8 }, { U1, 0.8 }, { CIOS, 0.7 }, { KON, 0.9 }, { PCHA, 0.8 }, { TE, 1.5 } } do
		local q = t - z[1]
		if q > -0.03 and q < 1 then bs = max(bs, z[2] * min(1, (q + 0.03) * 24) * exp(-4 * max(0, q)) + 0.4 * wid) end
	end
	self.lampa.Brightness = bs
end
function M:sila(t)
	local s = 0.08 * gladko(0.5, 0.9, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { KLIK.Glowa, 0.4, 6 }, { U1, 0.45, 6 }, { CIOS, 0.35, 6 }, { KON, 0.5, 6 }, { PCHA, 0.4, 6 }, { TE, 0.9, 6 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
