--!native
--!optimize 2
-- OBRONA „GOLDEN GATES”: kot w białym płaszczu rozkłada łapy i zapala nad sobą złoty łuk. Łuk odlatuje nad bramkę, z chmur wyrastają marmurowe kolumny,
-- siedzące koty ze skrzydłami i olbrzymie wrota. Skrzydła wrót zatrzaskują się tuż przed piłką, a piłka wbija się w gniazdo słońca.
-- Obrona: słońce rozbłyska promieniami, a wrota odbijają piłkę jak trampolina prosto w łapę bramkarza.
-- Gol: wrota wyginają się pod naporem, przez szparę bucha światło, zamek pęka i piłka wpada przez otwarte skrzydła w snopie światła; zamek spada kotu na głowę.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau, swoje ma w CzasWrot.luau.
-- Z czego to jest: rzeźby modele/skille/wrota.py (DaneWrot, DaneBudowli, DaneZamka, DanePosagu, DaneChmur, DaneSwiatla), łuk, iskry i promienie z kostek roju.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasWrot)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local DaneW, DaneB, DaneZ = require(script.Parent.DaneWrot), require(script.Parent.DaneBudowli), require(script.Parent.DaneZamka)
local DaneP, DaneC, DaneS = require(script.Parent.DanePosagu), require(script.Parent.DaneChmur), require(script.Parent.DaneSwiatla)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, Z, ZERO, TAU = Vector3.yAxis, Vector3.zAxis, Vector3.zero, 2 * math.pi
local M = {}
M.__index = M
local GOL, KL, U1, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z wrotami
local LAP, RZUT = Czas.LAP or 1e3, Czas.RZUT or 1e3
local LECI, STOI, OCZY, ZAMACH, TRZASK, SIAD, GLOWA, WYSKOK, ZNIKA = Moje.LECI, Moje.STOI, Moje.OCZY, Moje.ZAMACH, Moje.TRZASK, Moje.SIAD, Moje.GLOWA, Moje.WYSKOK, Moje.ZNIKA
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local SL, PROG, ZW = Styl.SLONCE, Styl.PROG, Styl.WROTA -- środek słońca, wysokość progu, odległość wrót od linii bramki
local KX, PX, PZ = 6.15, 9.7, ZW + 0.7 -- kolumny, posągi
local GR = 20

---------------------------------------------------------------- ruch wrót
local function pchniecie(t) -- 0–1: piłka napiera, zaraz potem wrota ją odpychają
	if t <= KON or t >= PEK then return 0 end
	local w = 0
	for _, s in Moje.PCHNIECIA do w = max(w, gladko(s - 0.32, s, t) * (1 - gladko(s + 0.04, s + 0.34, t))) end
	return w
end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
-- o ile stopni wygina się każdy z trzech pasów skrzydła (dodatnie: do bramki)
local PEKA = Moje.PEKA
local NAPOR = if GOL then { { PEK - 0.05, 0.4 }, { PEKA[1], 2.4 }, { PEKA[1] + 0.10, 1.8 }, { PEKA[2], 4.0 }, { PEKA[2] + 0.09, 3.3 }, { PEKA[3], 5.4 }, { PCHA, 6.4 } }
	else { { PCHA, 0 }, { PCHA + 0.13, 4.8 }, { WYSKOK - 0.08, 5.2 }, { WYSKOK, 0 }, { WYSKOK + 0.05, -2.0 }, { WYSKOK + 0.14, 1.0 }, { WYSKOK + 0.24, 0 } }
local function ugiecie(t)
	if t <= KON then return 0 end
	local w = 2.2 * exp(-9 * (t - KON)) * abs(sin(16 * (t - KON))) + 2.3 * pchniecie(t)
	if t < PCHA then
		w += 0.10 * gladko(KON + 0.3, KON + 0.7, t) * sin(t * 43) * (0.6 + pchniecie(t))
		if GOL then w += 0.35 * gladko(PEK, PCHA, t) * sin(t * 71) end
	end
	return max(-3, w * (if t < PCHA then 1 else 0) + (if t > (if GOL then PEK - 0.05 else PCHA) then klucze(NAPOR, t, 2) else 0))
end
local OTW = { { Moje.SKRZYDLA, rad(30) }, { 3.90, rad(80) }, { 4.12, rad(70) }, { 4.40, rad(74) }, { ZAMACH - 0.12, rad(74) }, { ZAMACH, rad(88) } }
local function otwarcie(t) -- kąt skrzydła: 0 zamknięte, 90° otwarte do środka
	if t < ZAMACH then return klucze(OTW, t, 2) end
	if t < TRZASK then return rad(88) * (1 - udzial(ZAMACH, TRZASK, t) ^ 2.2) end
	local e = t - TRZASK
	return rad(4.5) * exp(-11 * e) * abs(sin(24 * e))
end
local STAWY = { 13 * 0.35, 9 * 0.35, 5 * 0.35 } -- zawiasy pasów: odległość od środka wrót
local function pozaSkrzydla(t, st) -- st = −1 lewe, 1 prawe → obroty trzech pasów
	local a, b, c, prze = 0, 0, 0, 0
	local d = t - PCHA
	if GOL and d > 0 then -- WYRWANE: środek leci pierwszy, brzeg go dogania, potem skrzydło buja się pogięte na jednym zawiasie
		local bic = 1 - exp(-11 * d)
		a = rad(if st < 0 then 64 else 78) * bic + rad(20) * exp(-2.6 * d) * sin(10.5 * d)
		b = rad(30) * exp(-13 * d) + rad(17) - rad(26) * exp(-4.5 * d) * sin(15 * d)
		c = rad(34) * exp(-13 * d) + rad(25) - rad(34) * exp(-4.5 * d) * sin(15 * d - 0.6)
		prze = rad(if st < 0 then 9 else 4) * wyjscie(udzial(0.05, 0.55, d), 2) + rad(1.6) * exp(-2 * d) * sin(13 * d)
	else
		local g = rad(ugiecie(t))
		a, b, c = otwarcie(t) + g, 0.8 * g, 1.1 * g
	end
	return KAT(0, -st * a, 0) * KAT(0, 0, st * prze), KAT(0, -st * b, 0), KAT(0, -st * c, 0)
end
local function cofniecie(t) -- o ile środek zamkniętych wrót wgięty jest do bramki
	local g = rad(ugiecie(t))
	return (STAWY[1] - STAWY[2]) * sin(g) + (STAWY[2] - STAWY[3]) * sin(1.8 * g) + STAWY[3] * sin(2.9 * g)
end
local function odrzut(t) -- cała budowla cofa się od uderzenia
	local e, x = t - KON, 0
	if e > 0 then x += 0.30 * exp(-7 * e) * sin(24 * e) end
	x -= 0.10 * pchniecie(t)
	return -abs(x) * (if e < 0.4 then 1 else 0.6)
end
local function wyrasta(t, od, h, ile) -- wysokość rzeczy, która wyrasta z chmur i na końcu się w nie zapada; h: jej wysokość
	if t <= od then return -h end
	local x = udzial(od, od + (ile or 0.50), t)
	return -h * (1 - sprezyscie(x)) * (if x < 1 and sprezyscie(x) > 1 then 0.5 else 1)
end
local KON_ZN = if GOL then 0.52 else 0.95 -- ile trwa zapadanie
local WROTA_ZN = if GOL then 11.64 else ZNIKA -- po golu wrota i kolumny znikają pierwsze, żeby odsłonić piłkę w siatce
local function zapada(t, op, h, od)
	local x = udzial((od or ZNIKA) + op, (od or ZNIKA) + op + KON_ZN, t)
	return -h * x * x * (1.25 - 0.25 * x)
end

---------------------------------------------------------------- co widzi strzał: dwie połówki słońca po bokach piłki, klamki tuż za nimi, a wokół wrota
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	local w, cof = {}, if t > KON and t <= PCHA then cofniecie(t) else 0
	for i = 1, 2 do
		local st = if i == 1 then -1 else 1
		local p = BRAMA * (SL + V3(st * 1.62, 0, 1.0 - cof))
		local ku = (PK - p).Unit
		local g = BRAMA.ZVector
		g = (g - ku * g:Dot(ku)).Unit
		w[i] = CFrame.fromMatrix(p, g:Cross(ku), g)
	end
	return w
end
function M.nadgarstki(t) -- klamki: pionowe drążki, na które można coś nawinąć
	local w, cof = {}, if t > KON and t <= PCHA then 0.7 * cofniecie(t) else 0
	for i = 1, 2 do w[i] = { cf = BRAMA * CF(SL + V3((if i == 1 then -1 else 1) * 7.5 * 0.35, 0, 1.4 - cof)), bok = 0.36, dl = 2.4 } end
	return w
end
M.BRYLA = V3(9.3, 9.0, 1.5) -- zamknięte wrota
function M.tulow(t) return BRAMA * CF(0, PROG + 4.6, ZW + 0.35) end

---------------------------------------------------------------- piłka po obronie: wgniata wrota, one odbijają ją do łapy; na końcu wyrzut do strzelca
local rece
local function chwyty(kto)
	rece = rece or { kto:pilka(LAP), kto:pilka(RZUT) }
	return rece
end
function M.pilka(t, kto)
	local rk = chwyty(kto)
	if t < WYSKOK then return PK - BRAMA.ZVector * cofniecie(t) end
	if t < LAP then
		local x = udzial(WYSKOK, LAP, t)
		local s = PK - BRAMA.ZVector * cofniecie(WYSKOK)
		return s:Lerp(rk[1], x) + Y * (4 * 1.5 * x * (1 - x)) + BRAMA.ZVector * (4 * 0.9 * x * (1 - x))
	elseif t <= RZUT then
		return kto:pilka(t)
	end
	local x = udzial(RZUT, WRACA, t)
	return rk[2]:Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { STOI, 0.10 }, { TRZASK, 0.24 }, { KON, 0.14 } }
for _, w in if GOL then { { PEKA[1], 0.05 }, { PEKA[2], 0.08 }, { PEKA[3], 0.10 }, { PCHA, 0.42 }, { SIAD, 0.08 }, { GLOWA, 0.06 } } else { { PCHA, 0.22 }, { WYSKOK, 0.12 }, { LAP, 0.05 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- łuk: te same kostki stoją nad kotem, lecą nad bramkę i siadają na kolumnach
local LUK = {} -- { miejsce nad kotem, miejsce nad wrotami, bok tu, bok tam, ton, opóźnienie zapłonu }
for k, d in { { 21, 3.7, V3(5.0, 2.75, 0), 9.15, 0.58, 0.74, 0.0 }, { 17, 2.7, V3(4.35, 1.75, 0.35), 9.10, 0.48, 0.62, 0.10 } } do
	for i = 1, d[1] do
		local u = (i - 0.5) / d[1]
		local a = pi * (1 - u)
		local sr = V3(U.STOI.Position:Dot(BRAMA.XVector) - BRAMA.Position:Dot(BRAMA.XVector) + 2.0, 2.7, 0.9)
		table.insert(LUK, { sr + V3(d[2] * cos(a), d[2] * sin(a), 0), V3(d[3].X * cos(a), d[4] + d[3].Y * sin(a), ZW + 0.2 + d[3].Z), d[5], d[6], if k == 1 then (i % 2 + 1) else 2 + i % 2, abs(u - 0.5) * 0.30 + d[7], i, k })
	end
end
local function lukCF(t, i) -- → miejsce, bok
	local d = LUK[i]
	local z = sprezyscie(udzial(KL - 0.02 + d[6], KL + 0.22 + d[6], t))
	local op = 0.10 * los(i, 3)
	local x = gladko(LECI + op, STOI - 0.10 + op, t)
	local p = d[1] + V3(0, 0.10 * sin(5 * t + d[7] * 0.5) * (1 - x) + 0.6 * (gladko(2.86, LECI, t) - 1) * gladko(2.62, 2.86, t), 0)
	p = p:Lerp(d[2], x) + V3(0, 3.0 * 4 * x * (1 - x) * 0.5, 0)
	if t > STOI and t < STOI + 0.26 then p += V3(0, -0.28 * (1 - gladko(0.12, 0.26, t - STOI)) * exp(-9 * (t - STOI)) * abs(sin(15 * (t - STOI))), 0) end
	return p, mix(d[3], d[4], x) * z * (if d[7] % 2 == 0 then 1 else 0.93)
end

---------------------------------------------------------------- budowa
local TONY = { RGB(255, 246, 196), RGB(255, 208, 72), RGB(246, 158, 36), RGB(196, 104, 28), RGB(255, 252, 250), RGB(226, 216, 244), RGB(184, 172, 224), RGB(130, 200, 255) } -- 1–4 złoto, 5–7 chmura, 8 błękit krainy
local ZLOTO, PUCH, DESZCZ = { 1, 2, 3 }, { 5, 6, 7 }, { 2, 1, 3, 2, 8, 1, 4 }
-- chmury: wzór, miejsce, wielkość, kiedy wyrasta
local CHMURY = {
	{ 1, V3(-10.8, 0, 8.8), 1.00, 2.92 }, { 2, V3(-5.7, 0, 8.3), 0.90, 3.02 }, { 2, V3(3.3, 0, 8.5), 0.70, 3.08 }, { 1, V3(11.4, 0, 7.4), 1.00, 3.00 },
	{ 2, V3(-14.0, 0, 5.0), 1.30, 3.10 }, { 2, V3(14.2, 0, 3.8), 1.35, 3.14 }, { 3, V3(-7.6, 0, 11.0), 0.85, 3.20 }, { 2, V3(-10.4, 0, 1.6), 1.6, 3.06 }, { 3, V3(4.0, 0, 9.6), 0.60, 3.24 },
}
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	if GOL then s.glowaKota = sc.bramkarz:_poza(GLOWA).Head else chwyty(sc.bramkarz) end
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Wrota" .. n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.wrota = Mix.rzezba(dom, DaneW)
	s.posagi = { Mix.rzezba(dom, DaneP), Mix.rzezba(dom, DaneP) }
	s.kolumny = { bryla(DaneB, "Kolumna"), bryla(DaneB, "Kolumna") }
	s.schody, s.zamek, s.swiatlo, s.chmury = bryla(DaneB, "Schody"), bryla(DaneZ, "Zamek"), bryla(DaneS, "Swiatlo"), {}
	for i, c in CHMURY do s.chmury[i] = bryla(DaneC, "Chmura" .. c[1]) end
	s.luk = Mix.roj(dom, #LUK, TONY, { obr = BRAMA.Rotation })
	s.roj = Mix.roj(dom, 84, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 6, { TONY[1], TONY[2], TONY[5] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 206, 120), false, 0, 18, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek (cf w układzie bramki); skala: liczba albo Vector3, 0 ją chowa
	local jest = if type(skala) == "number" then skala > 0.02 else min(skala.X, skala.Z) > 0.02
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
local function jasnosc(x, m, ciemna) -- świecąca bryła: 0 przygaszona, 1 pełna barwa; x.jas pamięta tylko, co jest wpisane w część
	m = math.round(math.clamp(m, 0, 1) * 40) / 40
	if x.jas ~= m then
		x.jas = m
		x.m.Color = ciemna:Lerp(Color3.new(1, 1, 1), m)
	end
end
local function skoki(y, vy, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * GR * (y - r)))) / GR
		if cz <= l then break end
		cz -= l
		vy, y = (GR * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - GR / 2 * cz * cz)
end
function M:schowaj()
	for _, r in { self.luk, self.roj, self.gw } do r:schowaj() end
	for _, r in { self.wrota, self.posagi[1], self.posagi[2] } do r:schowaj() end
	for _, k in { self.kolumny[1], self.kolumny[2], self.schody, self.zamek, self.swiatlo } do poloz(k, 0) end
	for _, k in self.chmury do poloz(k, 0) end
	self.lampa.Brightness = 0
end
local function moc(t) -- 0–1: jak jasno świeci słońce na wrotach
	local d = t - PCHA
	local w = 0.30 + 0.06 * sin(2.6 * Tempo.gra(t)) + 0.70 * blysk(t - KON, 2.6) + 0.55 * pchniecie(t)
	if GOL then
		w += 0.6 * gladko(PEK, PCHA, t)
		if d > 0 then w = exp(-2.2 * d) end
	elseif d > 0 then
		w = max(blysk(d, 0.9), 0.4)
	end
	return w * gladko(3.8, 4.3, t)
end

---------------------------------------------------------------- jedna chwila
local PRZYGAS, SLEPE = RGB(196, 160, 118), RGB(150, 106, 74)
function M:_budowla(t)
	local d, cof = t - PCHA, odrzut(t)
	-- wrota
	local y = wyrasta(t, Moje.SKRZYDLA, 11.5, 0.56) + zapada(t, 0.02, 12, WROTA_ZN)
	if y > -11.4 then
		local poza = {}
		for i, st in { "L", "P" } do
			local a, b, c = pozaSkrzydla(t, if i == 1 then -1 else 1)
			poza[st .. "A"], poza[st .. "B"], poza[st .. "C"] = a, b, c
		end
		self.wrota:ustaw(BRAMA * CF(0, PROG + y, ZW + cof), 1, poza)
		local j = moc(t)
		for _, st in { "PrL", "PrP" } do
			jasnosc(self.wrota.k[st .. "C"], j * 1.15, PRZYGAS) -- fala jasności idzie od środka na zewnątrz
			jasnosc(self.wrota.k[st .. "B"], moc(t - 0.05), PRZYGAS)
			jasnosc(self.wrota.k[st .. "A"], moc(t - 0.10) * 0.9, PRZYGAS)
		end
	else
		self.wrota:schowaj()
	end
	-- schody i kolumny
	poloz(self.schody, if t < Moje.KOLUMNY[1] or t > WROTA_ZN + 0.3 + KON_ZN then 0 else 1, CF(0, wyrasta(t, Moje.KOLUMNY[1], 0.9, 0.35) + zapada(t, 0, 0.9, WROTA_ZN + 0.3), ZW + 0.02))
	for i, k in self.kolumny do
		local st = if i == 1 then -1 else 1
		local yk = wyrasta(t, Moje.KOLUMNY[i], 14.2) + zapada(t, 0.03 * i, 14.2, WROTA_ZN)
		if t > STOI and t < STOI + 0.5 then yk -= 0.16 * exp(-9 * (t - STOI)) * abs(sin(15 * (t - STOI))) end -- łuk siada
		local chw = 0
		if GOL and d > 0 then chw = 0.09 * wyjscie(min(1, d / 0.35), 2) + 0.05 * exp(-3 * d) * sin(11 * d) end -- podmuch odchyla kolumny na boki
		poloz(k, if yk < -14.1 then 0 else 1, CF(st * KX, yk, ZW + 0.2 + cof * 0.5) * KAT(0, 0, -st * chw))
	end
end
function M:_zamek(t)
	local d, k = t - PCHA, self.zamek
	local dom_ = V3(0, PROG + 21.7 * 0.35, ZW + 0.95) -- na styku skrzydeł, nad słońcem
	if t < ZAMACH - 0.05 then return poloz(k, 0) end
	if GOL and d > 0 then -- pęka: leci wysoko i spada na głowę bramkarza
		local cel = BRAMA:PointToObjectSpace(self.glowaKota * V3(0, 1.55 * Kot.SKALA + 0.35, 0))
		if t < GLOWA then
			local x = udzial(PCHA, GLOWA, t)
			poloz(k, mix(1, 0.86, x), CF(dom_:Lerp(cel, x) + V3(0, 4 * 5.4 * x * (1 - x), 0)) * KAT(-x * (4 * pi + pi / 2), 0.5 * x, 0))
		else -- odbija się, turla i kładzie na murawie
			local e = t - GLOWA
			local h = (1 - exp(-2.2 * e)) / 2.2
			local p = V3(cel.X - 5.2 * h, skoki(cel.Y, 5.0, 0.32, e, 0.35), cel.Z + 4.6 * h)
			poloz(k, 0.86 * (1 - gladko(0.42, 0.66, e)), CF(p) * KAT(-pi / 2 + 0.55 * exp(-2 * e) * sin(12 * e), 0, 5 * h))
		end
		return
	end
	local e = t - TRZASK - 0.03
	local yk = 0
	local kr = 0
	if e < 0 then -- spada z góry i zatrzaskuje się
		local x = udzial(ZAMACH - 0.05, TRZASK + 0.03, t)
		yk, kr = 5.5 * (1 - x ^ 2), pi * (1 - x)
	end
	local pe = 0
	if GOL then for i, s in PEKA do pe += exp(-8 * max(0, t - s)) * (if t > s then 1 else 0) * (0.10 + 0.05 * i) end end
	local cof = cofniecie(t) + (if t > KON then -odrzut(t) else 0)
	poloz(k, gladko(ZAMACH - 0.05, ZAMACH + 0.06, t) * (1 + 0.12 * blysk(e, 8)) * (if t > ZNIKA + KON_ZN then 0 else 1),
		CF(dom_ + V3(0, yk + zapada(t, 0.02, 12), -cof)) * KAT(0, 0, kr + pe * sin(t * 60) + (if GOL then 0.22 * gladko(PEKA[2], PCHA, t) else 0)))
end
local ROZL = { { OCZY, -58 }, { OCZY + 0.18, 14 }, { OCZY + 0.32, 0 }, { TRZASK - 0.10, 0 }, { TRZASK, -22 }, { TRZASK + 0.14, 12 }, { TRZASK + 0.34, 0 }, { PCHA, 0 } }
for _, w in if GOL then { { PCHA + 0.10, 16 }, { PCHA + 0.55, -26 } } else { { PCHA + 0.10, -30 }, { PCHA + 0.28, 16 }, { WYSKOK, 0 }, { LAP - 0.12, -30 }, { LAP + 0.06, 18 }, { LAP + 0.24, -26 }, { LAP + 0.42, 14 }, { LAP + 0.62, 0 }, { ZNIKA, 0 }, { ZNIKA + 0.3, -50 } } do table.insert(ROZL, w) end
function M:_posagi(t)
	local d, g = t - PCHA, Tempo.gra(t)
	local pil = BRAMA:PointToObjectSpace(self.sc.pilka.m.Position)
	for i, p in self.posagi do
		local st = if i == 1 then -1 else 1
		local od = Moje.POSAGI[i]
		local y = wyrasta(t, od, 9.4, 0.52) + zapada(t, 0.04 * i, 9.6)
		if y < -9.3 then
			p:schowaj()
			continue
		end
		local pod = V3(st * PX, y, PZ)
		local ob = KAT(0, -st * 0.62, 0)
		if GOL and d > 0 then ob = KAT(-0.13 * wyjscie(min(1, d / 0.3), 2) + 0.06 * exp(-3 * d) * sin(12 * d), 0, -st * 0.06 * wyjscie(min(1, d / 0.3), 2)) * ob end
		-- głowa pilnuje piłki
		local v = ob:VectorToObjectSpace(pil - pod - V3(0, 6, 0))
		local uw = gladko(OCZY, OCZY + 0.25, t)
		local yaw, pitch = math.clamp(math.atan2(v.X, max(0.5, v.Z)), -0.75, 0.75) * uw, math.clamp(math.atan2(v.Y, sqrt(v.X * v.X + v.Z * v.Z)), -0.35, 0.3) * uw
		local roz = rad(klucze(ROZL, t, 2) + 3.5 * sin(2.2 * g + i) * uw * (if GOL and d > 0 then 0 else 1))
		p:ustaw(BRAMA * CF(pod) * ob, 1, { Glowa = KAT(0, yaw, 0) * KAT(-pitch + (if GOL and d > 0 then 0.3 * gladko(0.3, 0.7, d) else 0), 0, 0), SkrzL = KAT(0, 0.25, 0) * KAT(0, 0, -roz), SkrzP = KAT(0, -0.25, 0) * KAT(0, 0, roz) })
		jasnosc(p.k.Oczy, gladko(OCZY, OCZY + 0.10, t) * (if GOL and d > 0 then 1 - gladko(0, 0.35, d) else 1), SLEPE)
	end
end
function M:_chmury(t)
	local g = Tempo.gra(t)
	for i, k in self.chmury do
		local c = CHMURY[i]
		local x = udzial(c[4], c[4] + 0.55, t)
		local kon = if GOL then (if i >= 5 then 11.46 else ZNIKA + 0.10 + 0.015 * i) else ZNIKA + 0.10 + 0.05 * i
		local zn = gladko(kon, kon + (if GOL then 0.36 else 1.3), t)
		local s = c[3] * sprezyscie(x) * (1 - zn)
		local od = V3(c[2].X, 0, c[2].Z - ZW)
		od = if od.Magnitude > 0.1 then od.Unit else Z
		-- trzask i podmuch odpychają chmury, one wracają
		local ps = 1.5 * wyjscie(udzial(TRZASK, TRZASK + 0.18, t), 2) * exp(-2.0 * max(0, t - TRZASK - 0.1)) + (if GOL then 2.6 else 1.1) * wyjscie(udzial(PCHA, PCHA + 0.25, t), 2) * exp(-1.2 * max(0, t - PCHA - 0.2)) + 0.4 * pchniecie(t)
		local p = c[2] + od * (ps + 1.6 * zn) + V3(0.30 * sin(0.7 * g + 1.7 * i), -0.20 - 0.4 * zn, 0.2 * sin(0.9 * g + 2.3 * i))
		local pul = 1 + 0.025 * sin(1.6 * g + 1.3 * i)
		poloz(k, if s < 0.03 then 0 else V3(s * pul * (1 + 0.06 * ps), s * (2 - pul) * (1 - 0.08 * ps), s * pul), CF(p) * KAT(0, i * 1.1, 0))
	end
end
function M:_swiatlo(t) -- smugi na murawie
	local d = t - PCHA
	local dl = gladko(OCZY - 0.10, OCZY + 0.30, t) * mix(1, 0.72, gladko(ZAMACH, TRZASK, t)) + 0.40 * blysk(t - KON, 3.2) + 0.25 * pchniecie(t)
	if GOL then dl += 0.25 * gladko(PEK, PCHA, t) + 0.35 * blysk(d, 2) else dl += 0.45 * blysk(d, 2.0) end
	dl *= 1 - gladko(ZNIKA - 0.10, ZNIKA + 0.40, t)
	local sz = mix(0.55, 1, gladko(OCZY - 0.1, OCZY + 0.4, t)) * (1 + 0.02 * sin(2 * Tempo.gra(t)))
	poloz(self.swiatlo, if dl < 0.05 then 0 else V3(sz, 1, dl), CF(0, -0.42, ZW + 2.3))
	if self.swiatlo.wl then jasnosc(self.swiatlo, 0.25 + moc(t) * 0.8 + (if t < TRZASK then 0.35 else 0), RGB(150, 116, 92)) end
end

function M:_luk(t)
	local r, d = self.luk, t - PCHA
	r:zacznij()
	if t > KL - 0.03 and t < ZNIKA + 0.75 then
		r:grupa(BRAMA * V3(0, 9, ZW))
		for i, k in LUK do
			local p, bok = lukCF(t, i)
			if GOL and d > 0 then -- cegły łuku rozlatują się i sypią na murawę
				local a, b, c = los(i, 5), los(i, 7), los(i, 9)
				local h = (1 - exp(-1.3 * d)) / 1.3
				local v = V3(p.X * (0.9 + 0.8 * a), 5 + 7 * b, 2 + 7 * c)
				p = V3(p.X + v.X * h, skoki(p.Y, v.Y, 0.36, d, 0.38), p.Z + v.Z * h)
				bok *= if k[8] == 1 then 1 - gladko(0.60 + 0.35 * b, 1.10 + 0.35 * b, d) else 1 - gladko(0.18 + 0.2 * b, 0.36 + 0.2 * b, d) -- mniejszy łuk gaśnie od razu, większy sypie się dalej
			else
				p += V3(0, zapada(t, 0.04, 13), 0)
				if not GOL and d > 0 and d < 1.2 then bok *= 1 + 0.25 * blysk(d - 0.3 * abs(k[7] / (if k[8] == 1 then 21 else 17) - 0.5), 6) end -- fala jasności biegnie od szczytu na boki
			end
			if p.Y > -0.6 then r:kostka(BRAMA * p, bok, k[5]) end
		end
	end
	r:skoncz()
end

local function promienie(roj, C, ob, n, r0, dl, gr, ton) -- wieniec promieni w płaszczyźnie wrót: gruby odcinek, przerwa, cienki czubek
	if dl < 0.1 or gr < 0.04 then return end
	for i = 1, n do
		local w = if i % 2 == 0 then 1 else 0.66
		local R = ob * KAT(0, 0, -i / n * TAU)
		roj:grupa(BRAMA * C, BRAMA.Rotation * R)
		local a, b = dl * w * 0.58, dl * w * 0.26
		roj:kostka(BRAMA * (C + R:VectorToWorldSpace(V3(0, r0 + a / 2, 0))), V3(gr * w, a, gr * w), ton[1])
		roj:kostka(BRAMA * (C + R:VectorToWorldSpace(V3(0, r0 + a + dl * w * 0.10 + b / 2, 0))), V3(gr * w * 0.62, b, gr * w * 0.62), ton[2])
	end
end
function M:_roj(t, ku)
	local roj, g, d = self.roj, Tempo.gra(t), t - PCHA
	local kot = self.sc.bramkarz
	local function fala(p, kier, od, dl, R0, R1, n, bok, ton, kat) -- fala: pierścień z kostek przodem do kier
		local y = (t - od) / dl
		if y > 0 and y < 1 then
			Mix.pierscien(roj, n, if kier == Y then CF(BRAMA * p) * BRAMA.Rotation else CFrame.lookAlong(BRAMA * p, BRAMA:VectorToWorldSpace(kier)) * KAT(pi / 2, 0, 0), mix(R0, R1, wyjscie(y, 3)), bok * min(1, y * 8) * (1 - gladko(0.4, 1, y)), function(_, i) return ton[i % #ton + 1] end, { kat = kat or 3 })
		end
	end
	local function puch(p, n, R, od, zyc, z) Mix.klab(roj, n, BRAMA * p, R, (t - od) / zyc, z, PUCH) end
	-- 1. ŁUK SIĘ ZAPALA: iskry schodzą się do łap, potem puch chmury spod nóg
	local z = udzial(1.90, KL - 0.03, t)
	if z > 0 and z < 1 then
		local c = V3(2.5, 2.6, 1.6)
		roj:grupa(BRAMA * c)
		for i = 1, 14 do
			local x = min(1, z * (1.15 + 0.3 * los(i, 2)) - 0.12 * los(i, 4))
			if x > 0 and x < 1 then roj:kostka(BRAMA * (c + KAT(0, 0, 2.2 * x) * Mix.kula(i, 14) * (4.2 * (1 - x ^ 1.7))), 0.30 * gladko(0, 0.2, x) * (1 - 0.4 * x), i % 3 + 1) end
		end
	end
	puch(V3(1.2, 0.3, 2.2), 9, 1.5, KL, 1.0, 11)
	puch(V3(4.0, 0.3, 1.8), 9, 1.4, KL + 0.05, 1.0, 13)
	-- odskok na bok i lądowanie
	puch(V3(2.7, 0.3, 1.6), 8, 1.3, 3.22, 0.7, 15)
	puch(V3(7.4, 0.2, 9.2), 9, 1.3, 3.57, 0.8, 17)
	-- 2. KOLUMNY I POSĄGI wyrastają: puch u podstaw
	for i, od in Moje.KOLUMNY do puch(V3((if i == 1 then -1 else 1) * KX, 0.3, ZW + 1.9), 9, 1.7, od + 0.04, 0.75, 20 + i) end
	for i, od in Moje.POSAGI do puch(V3((if i == 1 then -1 else 1) * PX, 0.3, PZ + 2.2), 8, 1.6, od + 0.04, 0.75, 24 + i) end
	-- łuk siada na kolumnach
	fala(V3(0, 10.2, ZW + 0.6), ku, STOI, 0.45, 3.5, 7.6, 20, 0.52, { 1, 2, 3 }, 2.4)
	-- 3. ŚWIATŁO Z OTWARTYCH WRÓT: złote drobinki płyną do środka
	local sila = gladko(OCZY, OCZY + 0.4, t) * (1 - gladko(ZAMACH, TRZASK - 0.02, t)) + 0.8 * gladko(KON + 0.5, KON + 1, t) * (1 - gladko(PCHA - 0.12, PCHA, t))
	if sila > 0.04 then
		roj:grupa(PK)
		for i = 1, 14 do
			local a, b = los(i, 11), los(i, 12)
			local x = (g * (0.40 + 0.25 * a) + b) % 1
			local q = V3((8.4 - 2 * a) * cos(i * 2.4) * (1 - x) ^ 0.8, 0.4 + (3 + 8 * b) * (1 - x) ^ 0.7, ZW + 1.2 + (4.5 + 2 * a) * (1 - x))
			q = V3(q.X, mix(q.Y, SL.Y, x * x), q.Z)
			roj:kostka(BRAMA * q, (0.22 + 0.16 * b) * sila * gladko(0, 0.15, x) * (1 - gladko(0.80, 1, x)), i % 3 + 1)
		end
	end
	-- 4. TRZASK i UDERZENIE
	local kuP = (L.gdzieKamera() - PK).Unit
	for st = -1, 1, 2 do puch(V3(st * 2.6, 0.9, ZW + 1.6), 9, 1.7, TRZASK - 0.01, 0.8, 30 + st) end
	fala(V3(SL.X, SL.Y, ZW + 1.0), Z, TRZASK, 0.50, 2.2, 7.8, 16, 0.72, { 1, 2, 5 }, 2.6)
	if t > KON and t < KON + 0.7 then
		local e = t - KON
		promienie(roj, V3(SL.X, SL.Y, ZW + 1.0), KAT(0, 0, 0.14 + 0.25 * e), 12, 2.2 + 3.2 * wyjscie(e / 0.7, 3), 3.0 * sin(pi * min(1, e / 0.7) ^ 0.5), 0.42 * (1 - gladko(0.35, 0.7, e)), { 1, 2 })
	end
	Mix.wybuch(roj, 14, PK, t - KON, { zas = 4.8, zyc = 0.75, bok = 0.40, spad = 4, kier = BRAMA.ZVector * 1.8, ton = DESZCZ, ziarno = 21 })
	-- 5. SIŁOWANIE: przez szparę między skrzydłami bucha światło
	for i, s in Moje.PCHNIECIA do Mix.wybuch(roj, 12, PK + kuP * 0.2, t - s, { zas = 3.6, zyc = 1.0, bok = 0.34, spad = 3, kier = BRAMA.ZVector * 1.4, ton = DESZCZ, ziarno = 40 + i }) end
	local sz = if t > KON and d < 0 then 0.9 * pchniecie(t) + (if GOL then 1.5 * gladko(PEK - 0.05, PCHA, t) else 0) elseif not GOL and d > 0 then 0.8 * blysk(d, 5) else 0
	if sz > 0.06 then
		local cof = cofniecie(t)
		for i = 1, 7 do
			local y = PROG + (if i <= 3 then 0.6 + 0.95 * i - 0.5 else 0.6 + 2.6 + 0.98 * i - 0.9)
			local w = 0.26 * sz * (0.8 + 0.3 * sin(t * 31 + 2 * i))
			roj:grupa(PK)
			roj:kostka(BRAMA * V3(0, y, ZW + 0.78 - cof), V3(w, 0.86, 0.22), 1)
			if i % 2 == 1 then roj:kostka(BRAMA * V3((los(i, 3) - 0.5) * 1.2 * sz, y + 0.2, ZW + 1.0 - cof + 1.3 * sz * ((3.2 * t + los(i, 8)) % 1)), 0.24 * sz * (1 - (3.2 * t + los(i, 8)) % 1), 2) end
		end
	end
	if GOL then
		-- 6a. ZAMEK PĘKA, WROTA WYLATUJĄ: podmuch, a piłka leci w snopie światła
		for i, s in PEKA do Mix.wybuch(roj, 6, BRAMA * V3(0, PROG + 7.6, ZW + 1.4), t - s, { zas = 2.2 + i * 0.5, zyc = 0.5, bok = 0.26, spad = 9, ton = ZLOTO, ziarno = 50 + i }) end
		Mix.wybuch(roj, 14, BRAMA * V3(0, SL.Y, ZW + 0.8), d, { zas = 9.5, zyc = 1.1, bok = 0.72, spad = 6, odRazu = true, kier = BRAMA.ZVector * 3, ton = DESZCZ, ziarno = 7, skad = function(i) return BRAMA.Rotation * (Mix.kula(i, 14) * V3(2.4, 3.4, 0.5)) end })
		fala(V3(0, SL.Y, ZW + 1), Z, PCHA, 0.55, 2.4, 11, 10, 1.25, { 1, 2, 5 }, 2.6)
		if d > 0 and d < 0.62 then -- smugi światła ciągną się tuż za piłką
			local A, B = V3(0, SL.Y, ZW + 1.25), BRAMA:PointToObjectSpace(U.T)
			local os_ = CFrame.lookAlong(ZERO, (B - A).Unit)
			local gdzie = BRAMA:PointToObjectSpace(self.sc.pilka.m.Position)
			local za = min((gdzie - A).Magnitude + 1.2, 6.5) * (1 - gladko(0.36, 0.62, d))
			for i = 1, 6 do
				local a = (i - 0.5) / 6 * TAU + 0.5 * d
				local dl, r = za * (if i % 2 == 0 then 0.95 else 0.6), if i % 2 == 0 then 1.35 else 1.7
				if dl > 0.2 then
					local p = gdzie - os_.LookVector * (dl / 2 + 0.5) + os_:VectorToWorldSpace(V3(r * cos(a), r * sin(a), 0))
					roj:grupa(BRAMA * p, BRAMA.Rotation * os_)
					roj:kostka(BRAMA * p, V3(0.24, 0.24, dl), if i % 2 == 0 then 1 else 2)
				end
			end
		end
		local sn = wyjscie(udzial(0.02, 0.26, d), 2) -- przez otwarte wrota światło kładzie się na murawie aż do siatki
		if sn > 0 and t < ZNIKA + 0.36 then
			local szer = 0.85 * (1 - gladko(ZNIKA, ZNIKA + 0.45, t))
			for i = -2, 2 do
				local dl = 8.2 * sn
				local R = KAT(0, i * 0.17, 0)
				local p = V3(i * 1.15, 0.04 + 0.02 * abs(i), ZW - 0.9) + R:VectorToWorldSpace(V3(0, 0, -dl / 2))
				roj:grupa(BRAMA * p, BRAMA.Rotation * R)
				roj:kostka(BRAMA * p, V3(szer, 0.10, dl), if i % 2 == 0 then 2 else 1)
			end
		end
		puch(V3(6.9, 0.2, 8.8), 12, 1.9, SIAD - 0.02, 0.9, 70)
		for st = -1, 1, 2 do puch(V3(st * 5.4, 0.4, ZW + 1.4), 10, 2.0, WROTA_ZN + 0.10, 0.9, 75 + st) end
		if self.glowaKota then Mix.wybuch(roj, 8, self.glowaKota * V3(0, 1.5 * Kot.SKALA, 0), t - GLOWA, { zas = 2.0, zyc = 0.45, bok = 0.26, spad = 5, ton = ZLOTO, ziarno = 73 }) end
	else
		-- 6b. SŁOŃCE ROZBŁYSKA: promienie obracają się powoli i gasną
		if d > 0 and d < 1.15 then
			local w = min(1, d / 0.10) * (1 - gladko(0.45, 1.15, d))
			promienie(roj, V3(SL.X, SL.Y, ZW + 1.1), KAT(0, 0, 0.35 * d), 14, 2.25 + 0.5 * d, 5.4 * wyjscie(min(1, d / 0.22), 3) * (0.35 + 0.65 * w), 0.55 * w, { 1, 2 })
		end
		fala(V3(SL.X, SL.Y, ZW + 1.2), Z, PCHA, 0.55, 2.2, 9.5, 20, 0.80, { 1, 2, 5 }, 2.6)
		Mix.wybuch(roj, 12, PK, t - WYSKOK, { zas = 3.4, zyc = 0.6, bok = 0.36, spad = 5, kier = BRAMA.ZVector * 1.5, ton = ZLOTO, ziarno = 81 })
		-- 6c. PIŁKA JAK MAŁE SŁOŃCE nad łapą
		local s = sprezyscie(udzial(LAP + 0.02, LAP + 0.30, t)) * (1 - gladko(RZUT, RZUT + 0.20, t))
		if s > 0.03 then
			local p = BRAMA:PointToObjectSpace(M.pilka(t, kot))
			local przod = CFrame.lookAlong(ZERO, -ku) * KAT(0, 0, 1.1 * g)
			for i = 1, 10 do
				local R = przod * KAT(0, 0, i / 10 * TAU)
				local dl = (if i % 2 == 0 then 0.72 else 0.46) * s * (1 + 0.10 * sin(4 * g + i))
				roj:grupa(BRAMA * p, BRAMA.Rotation * R)
				roj:kostka(BRAMA * (p + R:VectorToWorldSpace(V3(0, 1.22 + dl / 2, 0))), V3(0.30 * s, dl, 0.24 * s), if i % 2 == 0 then 2 else 3)
			end
		end
		Mix.wybuch(roj, 10, if t > LAP then M.pilka(LAP, kot) else PK, t - LAP, { zas = 3.0, zyc = 0.6, bok = 0.30, spad = 4, ton = ZLOTO, ziarno = 83 })
	end
end
function M:_gwiazdki(t, ku) -- (gol) krążą nad głową po uderzeniu zamkiem
	if not GOL or t < GLOWA or t > 14.4 then return end
	local gw, g = self.gw, Tempo.gra(t) - Tempo.gra(GLOWA)
	local p0 = self.sc.bramkarz.glowaCF * V3(0, 1.62 * Kot.SKALA + 0.75, 0)
	local rot = CFrame.lookAlong(ZERO, BRAMA:VectorToWorldSpace(-ku))
	local w, od = gladko(GLOWA + 0.05, GLOWA + 0.28, t), gladko(Czas.OTRZ + 0.05, Czas.OTRZ + 0.55, t)
	for i = 1, 4 do
		local a = 4.6 * g + i * TAU / 4
		local R = 1.75 + 2.6 * od
		gw:grupa(p0, rot * KAT(0, 0, 0.3 * sin(3 * a)))
		gw:kostka(p0 + BRAMA:VectorToWorldSpace(V3(R * cos(a), 0.12 * sin(2 * a) + 0.8 * od, R * sin(a))), 1.05 * w * (1 - od), i % 3 + 1)
	end
end

function M:_rysuj(t)
	if t < 1.85 or t > 15.65 then return self:schowaj() end
	local ku = BRAMA:VectorToObjectSpace(L.gdzieKamera() - BRAMA * SL).Unit
	self:_budowla(t)
	self:_zamek(t)
	self:_posagi(t)
	self:_chmury(t)
	self:_swiatlo(t)
	self:_luk(t)
	self.roj:zacznij()
	self:_roj(t, ku)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_gwiazdki(t, ku)
	self.gw:skoncz()
	local jest = gladko(OCZY - 0.2, OCZY + 0.2, t) * (1 - gladko(ZNIKA - 0.1, ZNIKA + 0.4, t))
	self.lampaZ.CFrame = CF(BRAMA * (if t < STOI - 0.3 then V3(2.5, 4.5, 3.5) else V3(0, 5.0, ZW + 5)))
	self.lampa.Brightness = 0.55 * jest + 0.8 * blysk(t - KL, 3) * (if t < STOI - 0.3 then 1 else 0) + 0.8 * blysk(t - KON, 5) + 1.3 * blysk(t - PCHA, 4)
end
function M:ustaw(t)
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila
	return max(0.35 * blysk(t - KL, 6), 0.3 * blysk(t - STOI, 6), 0.6 * blysk(t - KON, 6), (if GOL then 0.9 else 0.7) * blysk(t - PCHA, 6))
end
return M
