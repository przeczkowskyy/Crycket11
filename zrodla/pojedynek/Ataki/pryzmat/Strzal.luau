--!native
--!optimize 2
-- STRZAŁ „PRISM OVERDRIVE”: łapy kotka rysują krąg barw, nad piłką składa się wielki kryształ, z nieba uderza w niego białe światło i rozchodzi się na sześć
-- promieni. Kryształ spada przed piłkę, kopnięcie przebija go na wylot: piłka odbija się od trzech luster, a za nią przeplata się sześć wiązek.
-- Siłowanie: sześć luster celuje w piłkę, każde swoją barwą. Potem promienie po kolei skręcają w kryształ, a z niego wychodzi jeden biały promień.
-- Gol: promień wbija piłkę do siatki, wybucha gwiazda barw i nad bramką staje łuk tęczy. Obrona: kryształ i lustra pękają. Rzeźby: modele/skille/pryzmat.py.
-- Neon mają tylko krąg, rdzenie promieni, co trzecia belka wiązek, paski w tęczy i rój; kryształ, lustra i klejnoty są zwykłe (blask zalewał je w Studio).
-- Umowa jest w KONTRAKT.md. Z obrony strzał nie bierze niczego oprócz U.PK.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DanePryzmatu)
local DaneT = require(script.Parent.DaneTeczy)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local X, Y, ZERO, POZIOM = Vector3.xAxis, Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- rój: 1–6 barwy od czerwieni do fioletu, 7 biel, 8 szron
local TONY = { RGB(250, 74, 92), RGB(255, 152, 44), RGB(255, 220, 66), RGB(96, 218, 92), RGB(56, 188, 255), RGB(190, 104, 250), RGB(220, 232, 255), RGB(150, 214, 255) }
local ZLOTO = RGB(255, 236, 150) -- bramka po golu
local WSZYSTKIE = { 7, 1, 3, 5, 7, 2, 4, 6 }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z obroną
local TE = if GOL then Czas.U2 else Czas.SM -- piłka w siatce albo koniec strzału
local KRAG = 0.60 -- pierwszy łuk kręgu wychodzi z murawy
local SKLAD = 1.86 -- osiem części kryształu zatrzaskuje się
local SWIATLO = 2.12 -- biały promień z nieba trafia w kryształ
local SPADA0, SPADA1 = 2.60, 2.96 -- kryształ spada przed piłkę
local SKUPIA = 10.36 -- promienie zaczynają skręcać w kryształ
local PALI = PCHA - 0.16 -- z kryształu wychodzi biały promień
local GASNIE = 14.05 -- (gol) tęcza zaczyna znikać
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BX, BZ = BRAMA.XVector, BRAMA.ZVector
local OS = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału; +Z patrzy na strzelca i na kamerę

---------------------------------------------------------------- tor piłki: proste odcinki od lustra do lustra
local function po(x, y, bok) return V3(mix(B0.X, PK.X, x), y, mix(B0.Z, PK.Z, x)) + R * bok end
local KB = B0 + F * min(3.5, 0.244 * (PK - B0):Dot(F)) - R * 1.25 + Y * (3.7 - B0.Y) -- tu kryształ czeka na kopnięcie; przy krótkiej drodze (dzwon) bliżej, bo inaczej piłka doskakuje do niego i staje
local W = { B0, KB - Y * 0.7, po(0.36, 5.8, -3.2), po(0.60, 5.3, -0.4), po(0.82, 8.8, -2.6), PK }
local CHWILE = { U1, U1 + 0.10, 3.60, 4.06, 4.52, KON } -- kiedy piłka mija kolejne punkty
local PRZEBICIE = CHWILE[2]
local function odcinek(t) -- numer odcinka i jaka część już za piłką
	for k = 1, 5 do
		if t < CHWILE[k + 1] or k == 5 then return k, udzial(CHWILE[k], CHWILE[k + 1], t) end
	end
	return 5, 1
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.85, WRACA -- (gol) piłka wraca po świetle: z siatki do lustra, od lustra pod nogi strzelca
local C0 = V3(B0.X, RP, B0.Z)
local function wSiatce(tt)
	local q = tt - TE
	local w = klucze(UGI, min(tt, TE + 0.28), 2)
	local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
	return BRAMA * V3(HIT.X + 0.7 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
end
local ODBICIE = wSiatce(NIES0):Lerp(C0, 0.42) - R * 3.4 -- tu stoi lustro w drodze powrotnej
local function powrot(x) return if x < 0.45 then wSiatce(NIES0):Lerp(ODBICIE, x / 0.45) else ODBICIE:Lerp(C0, (x - 0.45) / 0.55) end
function M.pilka(t)
	if t <= U1 then -- światło unosi piłkę
		return V3(B0.X, mix(RP, B0.Y, gladko(SWIATLO, SWIATLO + 0.4, t)) + 0.34 * sin(pi * udzial(SWIATLO, SWIATLO + 0.40, t)), B0.Z)
	elseif t <= KON then
		local k, x = odcinek(t)
		return W[k]:Lerp(W[k + 1], x)
	elseif t <= PCHA then
		return PK + BX * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BZ * (0.10 * sin(t * 23))
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C0 + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.2) end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return powrot(x * x * (3 - 2 * x))
	end
	return C0 + Y * skoki(0, 1.6, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { SWIATLO, 0 }, { 2.7, 0.5 }, { U1, 0.6 }, { U1 + 0.25, 5 }, { KON, 27 }, { PCHA, 34 }, { TE, 42 }, { TE + 0.25, 44 }, { TE + 1.4, 42 }, { TE + 2.3, 12 * pi }, { NIES0, 12 * pi }, { NIES1 + 0.1, 8 * pi }, { D, 8 * pi } }
	else { { 0, 0 }, { SWIATLO, 0 }, { 2.7, 0.5 }, { U1, 0.6 }, { U1 + 0.25, 5 }, { KON, 27 }, { PCHA, 34 }, { Czas.LAP, 39 }, { Czas.RZUT, 39 }, { WRACA, 46.5 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { SKLAD, 0.08 }, { SPADA1, 0.12 }, { U1, 0.16 }, { CHWILE[3], 0.07 }, { CHWILE[4], 0.08 }, { CHWILE[5], 0.10 }, { KON, 0.38 }, { PCHA, 0.30 } }
if GOL then table.insert(M.WSTRZASY, { TE, 0.36 }) end

---------------------------------------------------------------- budowa
local NB, OGON, CELA = 7, 19, 2.7 -- wiązka za piłką: tyle kawałków na barwę, długość w studach boiska, długość kawałka
local STAW = {}
for _, d in { Dane, DaneT } do for _, k in d.kosci do STAW[k[1]] = V3(k[3], k[4], k[5]) end end
-- te same belki, ale świecące (dane bez zmian, inny materiał)
local DaneB = { krok = DaneT.krok, barwy = DaneT.barwy, kosci = {}, siatki = {} }
for _, d in DaneT.siatki do
	if string.sub(d.kosc, 1, 5) == "Belka" then table.insert(DaneB.siatki, { kosc = d.kosc, neon = true, v = d.v, q = d.q }) end
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, klatka = 0, czesci = {} }, M)
	local function bryly(n, dane, nazwa) -- nazwa: tekst albo funkcja(i)
		local t = {}
		for i = 1, n do
			local m = Mix.czesc(dane, if type(nazwa) == "string" then nazwa else nazwa(i)):Clone()
			m.Name, m.Transparency, m.Parent = "Pryzmat", 1, dom
			t[i] = { m = m, b = m.Size, wl = false, kl = 0 }
			table.insert(s.czesci, t[i])
		end
		return t
	end
	local function barwa(x) return function(i) return x .. ((i - 1) % 6 + 1) end end
	s.roj = Mix.roj(dom, 96, TONY, { obr = OS })
	s.krysztal = Mix.rzezba(dom, { krok = Dane.krok, barwy = Dane.barwy, kosci = { unpack(Dane.kosci, 1, 8) }, siatki = { unpack(Dane.siatki, 1, 8) } })
	s.krag = bryly(6, Dane, barwa("Luk"))
	s.lustra = bryly(9, Dane, "Lustro") -- 1–3 na torze, 4–9 wokół obrony
	s.biale, s.rdzenie = bryly(7, Dane, "Bialy"), bryly(7, Dane, "Rdzen")
	s.klejnoty = bryly(12, Dane, barwa("Klejnot"))
	s.promienie, s.zary = bryly(12, DaneT, barwa("Promien")), bryly(12, DaneT, barwa("Zar"))
	s.belki, s.swiatla = bryly(6 * NB, DaneT, barwa("Belka")), bryly(6 * (NB // 3 + 1), DaneB, barwa("Belka"))
	s.tecza = if GOL then bryly(9, DaneT, function(i) return "Tecza" .. i end) else {}
	s.pasy = if GOL then bryly(9, DaneT, function(i) return "Pasy" .. i end) else {}
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 244, 255), 15, 0, false, s.lampaZ
	s.lampa = l
	return s
end
-- Każda część, której nikt nie położył w tej klatce, znika sama (koniec `ustaw`). cf już na boisku; skala: liczba albo Vector3.
function M:_poloz(k, skala, cf)
	if (if type(skala) == "number" then skala else min(skala.X, skala.Y, skala.Z)) < 0.02 then return end
	k.kl = self.klatka
	if not k.wl then
		k.wl = true
		k.m.Transparency = 0
	end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
function M:_zgas()
	for _, k in self.czesci do
		if k.wl and k.kl ~= self.klatka then
			k.wl = false
			k.m.Transparency = 1
		end
	end
end
function M:schowaj()
	self.klatka += 1
	self:_zgas()
	self.roj:schowaj()
	self.krysztal:schowaj()
	self.lampa.Brightness = 0
end

local function wybija(t, od, ile) return sprezyscie(udzial(od, od + (ile or 0.26), t)) end
local function impuls(t, od, k) return if t < od then 0 else exp(-k * (t - od)) end
-- bryła wzdłuż `gora` (jednostkowy); `prawo`: prawa strona patrzącego
local function stoi(p, gora, prawo)
	local x = prawo - gora * prawo:Dot(gora)
	x = if x.Magnitude > 0.05 then x.Unit else (Y:Cross(gora) + X * 0.01).Unit
	return CFrame.fromMatrix(p, x, gora)
end
local function wzdluz(a, b) -- bryła leżąca wzdłuż Z między dwoma punktami boiska
	local d = b - a
	return if abs(d.Unit.Y) > 0.98 then CFrame.lookAlong((a + b) / 2, d, F) else CFrame.lookAlong((a + b) / 2, d)
end
-- promień numer i od a (cienki koniec) do b; gr: grubość
function M:_promien(i, a, b, gr, prawo)
	local d = b - a
	if d.Magnitude < 0.2 then return end
	local sk, cf = V3(gr, d.Magnitude / 2.4, gr), stoi(a, d.Unit, prawo)
	self:_poloz(self.promienie[i], sk, cf)
	self:_poloz(self.zary[i], sk, cf)
end
-- kawałek wiązki: nr po kolei wzdłuż toru, i = barwa; świeci co trzeci, na skos przez wszystkie barwy, więc światło nie zlewa się w jedną plamę
function M:_belka(nr, i, skala, cf)
	if (nr + i) % 3 == 0 then
		self:_poloz(self.swiatla[(nr + i) // 3 % (NB // 3 + 1) * 6 + i], skala, cf)
	else
		self:_poloz(self.belki[nr % NB * 6 + i], skala, cf)
	end
end
-- biały promień: kawałki od `od` do `n` wzdłuż łamanej; zwraca następny wolny kawałek
function M:_bialy(nr, a, b, gr, t)
	local dl = (b - a).Magnitude
	if dl < 0.1 or gr < 0.02 then return nr end
	local n = max(1, math.round(dl / 2.7))
	for i = 0, n - 1 do
		local k = self.biale[nr]
		if not k then return nr end
		local g = gr * (1 + 0.07 * sin(t * 38 - 1.7 * nr))
		local sk, cf = V3(g, g, dl / n / 1.2), wzdluz(a:Lerp(b, i / n), a:Lerp(b, (i + 1) / n)) * KAT(0, 0, 0.5 * pi * (nr % 4))
		self:_poloz(k, sk, cf)
		self:_poloz(self.rdzenie[nr], sk, cf)
		nr += 1
	end
	return nr
end
-- lustro w punkcie p patrzy wzdłuż n (na boisku)
local function tafla(p, n, skret)
	local x = Y:Cross(n)
	x = if x.Magnitude > 0.05 then x.Unit else X
	return CFrame.fromMatrix(p, x, n:Cross(x), n) * KAT(0, 0, skret or 0)
end
-- bryła odlatuje: e = sekundy od pęknięcia; zwraca wielkość i miejsce
local function odlot(cf, sk, e, od, sila, i, zyc)
	local a, b = los(i, 41), los(i, 42)
	local kier = cf.Position - od
	kier = (if kier.Magnitude > 0.1 then kier.Unit else Y) + Y * 0.35
	local p = kier * (sila * (0.7 + 0.6 * a) * (1 - exp(-2.6 * e)) / 2.6) - Y * (5 * e * e)
	return sk * (1 - gladko(0.25, 1, e / (zyc * (0.8 + 0.4 * b)))), CF(p) * cf * KAT((a - 0.5) * 6 * e, (b - 0.5) * 5 * e, (0.5 - a) * 6 * e)
end

---------------------------------------------------------------- KRYSZTAŁ: osiem części wiruje i zatrzaskuje się; x = 0 rozsypany … 1 cały
local SK = 2.6
local function rozsypany(x, t)
	local pozy = {}
	for i = 1, 8 do
		local q = 1 - wyjscie(udzial(0.045 * (i - 1), 0.68 + 0.045 * (i - 1), x), 3) ^ 2
		if q > 0.001 then
			local s = STAW["Kr" .. i].Unit * V3(1.5, 1, 1.5)
			pozy["Kr" .. i] = CFrame.fromAxisAngle(Y, 2.4 * q) * CF(s * (5.2 * q)) * KAT(2.6 * q * (los(i, 1) - 0.3), 3 * q, 2.2 * q * (los(i, 2) - 0.5)) * CFrame.identity
		end
	end
	return pozy
end

---------------------------------------------------------------- 1. KATA: krąg barw, kryształ, światło z nieba, sześć promieni
local SRODEK = V3(B0.X, 0, B0.Z) - F * 1.2 + R * 0.5 -- środek kręgu: między piłką a kotkiem
local KA = B0 + Y * 5.3 + F * 1.6 - R * 1.3 -- tu kryształ się składa: z kamery gracza widać go obok głowy kotka
local SKR = 2.45
function M:_kata(t, r)
	local roj = self.roj
	-- krąg: łuki wyrastają jeden po drugim, przy kopnięciu rozchodzą się jak fala
	local fala = udzial(U1, U1 + 0.5, t)
	local obr = OS * KAT(0, 0.30 * (t - KRAG), 0)
	if fala < 1 then
		for i, k in self.krag do
			local w = wybija(t, KRAG + 0.10 * (i - 1), 0.30) * (1 - gladko(0.2, 1, fala)) * (1 + 0.8 * impuls(t, SWIATLO + 0.10, 6))
			local s = SKR * (1 + 0.7 * wyjscie(fala, 2)) * mix(0.8, 1, min(1, w))
			self:_poloz(k, V3(s, SKR * w, s), L.W(CF(SRODEK) * obr))
			local a = rad((i - 0.5) * 60 - 90)
			Mix.wybuch(roj, 4, SRODEK + obr * V3(cos(a) * 1.75 * SKR, 0.2, sin(a) * 1.75 * SKR), t - KRAG - 0.10 * (i - 1), { zas = 1.3, zyc = 0.55, bok = 0.30, spad = 6, kier = Y * 1.8, ziarno = 20 + i, ton = { i, 7 } })
		end
	end
	-- kryształ
	local spada = udzial(SPADA0, SPADA1, t)
	local p = KA:Lerp(KB, spada ^ 1.7) + Y * (0.16 * sin(t * 2.6) * gladko(SKLAD, SKLAD + 0.3, t) * (1 - spada))
	if t > 1.0 and t < PRZEBICIE + 0.42 then
		local x = udzial(1.0, SKLAD, t)
		local sk = SK * gladko(0.98, 1.35, t) * (1 + 0.14 * impuls(t, SKLAD, 7) + 0.10 * impuls(t, SWIATLO, 7) + 0.06 * sin(t * 40) * gladko(SPADA1, U1, t))
		local cf = CF(p) * OS * KAT(0, 0.42 * sin(t * 1.5 + 0.4) * gladko(SKLAD, SKLAD + 0.5, t) * (1 - spada) + TAU * gladko(0, 1, spada) - 2.2 * (1 - wyjscie(x, 2)), 0)
		self.krysztal:ustaw(cf, sk, if t < SKLAD then rozsypany(x, t) else nil)
		if t > PRZEBICIE then self.krysztal:odlot(t - PRZEBICIE, KB - F * 0.5 + Y * 1.6, 15, 0.42) end
	end
	Mix.wybuch(roj, 14, p, t - SKLAD, { zas = 4.2, zyc = 0.6, bok = 0.34, spad = 3, ziarno = 31, ton = { 7, 8, 5, 6 }, dol = false })
	Mix.wybuch(roj, 14, V3(KB.X, 0.2, KB.Z), t - SPADA1, { zas = 3.0, zyc = 0.55, bok = 0.36, spad = 7, ziarno = 32, kier = Y * 1.6, ton = WSZYSTKIE })
	-- światło z nieba i sześć promieni do kręgu
	local sw = gladko(SWIATLO - 0.14, SWIATLO, t) * (1 - gladko(SPADA0 - 0.12, SPADA0 + 0.06, t))
	if sw > 0.01 then
		local g, d = L.P(KA + Y * 15), L.P(p + Y * (1.15 * SK))
		self:_bialy(1, g, g:Lerp(d, udzial(SWIATLO - 0.14, SWIATLO, t)), 1.9 * sw, t)
	end
	for i = 1, 6 do
		local w = wybija(t, SWIATLO + 0.012 * i, 0.18) * (1 - gladko(SPADA0 - 0.10 + 0.012 * i, SPADA0 + 0.10 + 0.012 * i, t))
		if w > 0.02 then
			local a = rad((i - 0.5) * 60 - 90)
			local z, do_ = L.P(p - Y * 0.8), L.P(SRODEK + obr * V3(cos(a) * 1.75 * SKR, 0.5, sin(a) * 1.75 * SKR))
			self:_promien(i, z:Lerp(do_, 0.22), z:Lerp(do_, mix(0.24, 0.98, min(1, w))), 1.45 * w * (1 + 0.06 * sin(t * 24 + i * 2)), r.prawo)
		end
	end
	-- klejnoty krążą wokół kryształu, potem wpadają do środka, a po przebiciu rozlatują się
	for i, k in self.klejnoty do
		local a, b, c = los(i, 81), los(i, 82), los(i, 83)
		local w = gladko(0.72 + 0.05 * i, 1.10 + 0.05 * i, t)
		if w > 0 and t < PRZEBICIE then
			-- po obu stronach kryształu, nigdy między nim a kamerą
			local st = if i % 2 == 0 then 1 else -1
			local q = V3(KA.X, mix(0.4, KA.Y - 2.6 + 5.4 * a, w), KA.Z) + R * (st * mix(3.0, 5.2, b) + 0.35 * sin(t * 1.3 + i)) + F * mix(0, 2.5, c) + Y * (0.28 * sin(t * 2.4 + i * 1.9))
			local do_ = gladko(SPADA0 + 0.02 * (i % 4), SPADA0 + 0.26 + 0.02 * (i % 4), t)
			q = q:Lerp(p, do_)
			self:_poloz(k, mix(0.95, 1.45, c) * w * (1 - do_), CF(L.P(q)) * L.obrot(q) * OS * KAT(0.3 * sin(t + i), 0.9 * t + i, 0.2))
		elseif t >= PRZEBICIE and t < PRZEBICIE + 0.7 then
			local sk, cf = odlot(L.W(CF(KB + (Mix.kula(i, 12)) * 1.2) * OS), mix(0.9, 1.4, c), t - PRZEBICIE, L.P(KB - F * 0.8 + Y * 0.8), 17, i, 0.5)
			self:_poloz(k, sk, cf)
		end
	end
end

---------------------------------------------------------------- 2. LOT: sześć wiązek przeplata się między lustrami
local ROZ = {} -- [punkt toru][barwa] = odsunięcie wiązki od środka; za każdym lustrem kolejność się odwraca, więc wiązki się krzyżują
for k = 1, 6 do
	ROZ[k] = {}
	local s = ({ 0, 0, 1, 1, 1, 0 })[k]
	local E = ({ X, X, (Y * 0.85 + R * 0.55).Unit, (Y * 0.5 - R * 0.9).Unit, (Y * 0.35 + R * 0.95).Unit, X })[k]
	for i = 1, 6 do
		local u = (i - 3.5) / 2.5
		ROZ[k][i] = (E * (2.2 * u) + E:Cross(F) * (0.35 * (if i % 2 == 0 then 1 else -1))) * s
	end
end
function M:_lot(t, r)
	if t < U1 or t > KON + 0.5 then return end
	local B, dl, n, od, nr = {}, {}, {}, { 0 }, { 0 }
	for k = 1, 6 do B[k] = L.P(W[k]) end
	for k = 1, 5 do
		dl[k] = (B[k + 1] - B[k]).Magnitude
		n[k] = max(1, math.round(dl[k] / CELA))
		od[k + 1], nr[k + 1] = od[k] + dl[k], nr[k] + n[k]
	end
	local k, x = odcinek(t)
	local glowa = od[k] + x * dl[k]
	-- biały promień od nogi do kryształu
	local b0 = 1 - gladko(PRZEBICIE + 0.06, PRZEBICIE + 0.26, t)
	if b0 > 0.02 then self:_bialy(1, B[1]:Lerp(B[2], 0.15), L.P(r.p):Lerp(B[2], if k > 1 then 1 else 0), 1.1 * b0, t) end
	-- sześć wiązek: kawałki stoją tam, gdzie przeleciała piłka, a przy samej piłce schodzą się w jeden punkt
	local zasieg = OGON * (1 - gladko(KON - 0.05, KON + 0.40, t))
	local ile = 0
	for q = k, 2, -1 do
		for c = n[q] - 1, 0, -1 do
			local d0 = od[q] + dl[q] * c / n[q]
			local d1 = min(glowa, od[q] + dl[q] * (c + 1) / n[q])
			local gr = 1 - gladko(0.45 * zasieg, zasieg, glowa - (d0 + d1) / 2)
			if d1 - d0 > 0.08 and gr > 0.03 and ile < NB then
				ile += 1
				local x0, x1 = (d0 - od[q]) / dl[q], (d1 - od[q]) / dl[q]
				local s0, s1 = gladko(-1.5, 4.5, glowa - d0), gladko(-1.5, 4.5, glowa - d1)
				local a0, b1 = W[q]:Lerp(W[q + 1], x0), W[q]:Lerp(W[q + 1], x1)
				for i = 1, 6 do
					local a = L.P(a0 + ROZ[q][i]:Lerp(ROZ[q + 1][i] * -1 * (if q % 2 == 0 then -1 else 1), x0) * s0)
					local b = L.P(b1 + ROZ[q][i]:Lerp(ROZ[q + 1][i] * -1 * (if q % 2 == 0 then -1 else 1), x1) * s1)
					local g = 1.55 * gr * (1 + 0.10 * sin(t * 20 + i * 1.7 + c))
					self:_belka(nr[q] + c, i, V3(g, g, (b - a).Magnitude / 1.2 + 0.06), wzdluz(a, b))
				end
			end
		end
	end
	-- lustra: wyskakują tuż przed piłką, błyskają przy odbiciu i znikają
	for j = 1, 3 do
		local q, tj = j + 2, CHWILE[j + 2]
		local w = wybija(t, tj - 0.34, 0.24) * (1 - gladko(tj + 0.05, tj + 0.20, t))
		if w > 0.02 then
			local we, wy = (B[q] - B[q - 1]).Unit, (B[q + 1] - B[q]).Unit
			local nn = ((wy - we).Unit - we * 0.5 + (L.gdzieKamera() - B[q]).Unit * 0.8).Unit -- mocniej ku kamerze niż w fizyce: widać taflę, a nie sam brzeg
			self:_poloz(self.lustra[j], 2.25 * w * (1 + 0.20 * impuls(t, tj, 8)), tafla(B[q] - nn * (1.25 + 0.5 * impuls(t, tj, 6)), nn, 0.5 * (1 - w)))
		end
		Mix.wybuch(self.roj, 16, W[q], t - tj, { zas = 3.4, zyc = 0.6, bok = 0.42, spad = 4, ziarno = 40 + j, ton = WSZYSTKIE })
	end
end

---------------------------------------------------------------- 3. OGNISKO (przy bramce, punkty na boisku): sześć luster celuje w piłkę, potem w kryształ
local LUSTRA = {}
for i, p in { V3(-5.0, 3.7, 2.4), V3(-6.3, 0.9, 3.2), V3(-4.5, -1.7, 5.4), V3(4.5, -1.7, 5.4), V3(6.3, 0.9, 3.2), V3(5.0, 3.7, 2.4) } do
	local q = PK + BRAMA:VectorToWorldSpace(p)
	LUSTRA[i] = V3(q.X, max(1.7, q.Y), q.Z)
end
function M:_ognisko(t, r)
	if t < KON - 0.40 or t > PCHA + 1.3 then return end
	local roj, prawo = self.roj, r.prawo
	local z = (PK - L.gdzieKamera()) * POZIOM
	local kam = -z.Unit
	local boj = gladko(5.5, 10.2, t) -- przez całe siłowanie promienie grubieją
	local Q = PK + (self.skad * -5.6) + Y * 4.4
	-- kryształ składa się jeszcze za planszami, więc przy PEK już czeka
	if t > 9.3 then
		local sk = 1.75 * gladko(9.3, 9.6, t) * (1 + 0.05 * sin(t * 34) * gladko(SKUPIA, PALI, t) + 0.16 * impuls(t, PALI, 6))
		self.krysztal:ustaw(CF(Q) * CFrame.lookAlong(ZERO, -kam) * KAT(0, 0.25 * sin(t * 2), 0), sk, if t < 10.3 then rozsypany(udzial(9.3, 10.3, t), t) else nil)
		local od = t - (if GOL then TE + 0.04 else PCHA + 0.10)
		if od > 0 then
			if od < 0.55 then self.krysztal:odlot(od, Q + self.skad * 1.5, 13, 0.55) else self.krysztal:schowaj() end
		end
	end
	for i, p in LUSTRA do
		local w = wybija(t, KON - 0.36 + 0.035 * i, 0.30)
		local skreca = gladko(SKUPIA + 0.055 * (i - 1), SKUPIA + 0.20 + 0.055 * (i - 1), t)
		local cel = PK:Lerp(Q, skreca) + (kam * 1.6 + Y * 0.6) * sin(pi * skreca)
		local nn = ((cel - p).Unit + kam * 1.7).Unit
		local cf = tafla(p + Y * (0.10 * sin(t * 1.4 + i)), nn, 0.10 * sin(t * 1.1 + 2 * i))
		local sk = 1.55 * w * (1 + 0.12 * impuls(t, KON, 6))
		if GOL then -- zrobiły swoje: zwijają się, zanim piłka wpadnie do siatki
			sk *= 1 - gladko(PCHA + 0.14 + 0.02 * i, PCHA + 0.30 + 0.02 * i, t)
		else -- pękają jedno po drugim
			local m = t - PCHA - 0.04 * i
			if m > 0 then
				sk, cf = odlot(cf, sk, m, PK, 13, i + 20, 0.52)
				Mix.wybuch(roj, 7, p, m, { zas = 3.4, zyc = 0.7, bok = 0.46, spad = 8, ziarno = 60 + i, ton = { i, 7, 8 } })
			end
		end
		self:_poloz(self.lustra[3 + i], sk, cf)
		-- promień: cienki przy piłce, gruby przy lustrze
		local swieci = gladko(KON - 0.10 + 0.02 * i, KON + 0.06 + 0.02 * i, t) * (1 - gladko(PALI + 0.03, PCHA + 0.05, t)) -- kryształ wciąga barwy i oddaje biel
		if swieci > 0.02 then
			local kier = (p - cel).Unit
			local a, b = cel + kier * mix(1.15, 1.6, skreca), p - kier * 0.25
			b = a:Lerp(b, swieci)
			local g = mix(1.15, 1.85, boj) * (1 + 0.08 * sin(t * (if t > 5.5 and t < 10.2 then 7 else 21) + i * 2.1) + 0.5 * impuls(t, KON, 6)) * mix(0.5, 1, swieci)
			self:_promien(i, a, b, g, prawo)
			for j = 0, 1 do -- jasne kostki biegną po promieniu do piłki
				local x = (t * (if t > 5.5 and t < 10.2 then 0.8 else 2.2) + i * 0.37 + j / 2) % 1
				local q = b:Lerp(a, x) + kam * (0.35 * g)
				roj:grupa(q, CFrame.lookAlong(ZERO, kier))
				roj:kostka(q, 0.42 * g * sin(pi * x) ^ 0.5 * swieci, 7)
			end
		end
	end
	-- obręcz z kostek wokół piłki w sześciu barwach
	local ob = gladko(KON + 0.05, KON + 0.30, t) * (1 - gladko(SKUPIA + 0.1, PALI, t))
	if ob > 0.02 then
		Mix.pierscien(roj, 12, CFrame.lookAlong(PK - kam * 0.3, kam) * KAT(pi / 2, 0, 0), 1.75 * (1 + 0.05 * sin(t * 3)) + 1.2 * (1 - ob), 0.42 * ob, function(_, i) return (i - 1) // 2 + 1 end, { faza = 0.5 * t, kat = 4 })
	end
	for j = 0, 1 do -- iskry, które co chwilę pryskają spod piłki
		local okres = 0.95
		local nr = ((t - 5.4) / okres + j / 2) // 1
		local t0 = (nr - j / 2) * okres + 5.4
		if t0 > 5.3 and t0 < SKUPIA - 0.4 then
			Mix.wybuch(roj, 6, PK + kam * 0.8, t - t0, { zas = 2.6, zyc = 0.7, bok = 0.34, spad = 6, ziarno = nr + 50 * j, ton = WSZYSTKIE })
		end
	end
	-- BIAŁY PROMIEŃ: z kryształu w piłkę, a po golu dalej, aż do siatki
	if t > PALI then
		local zanika = if GOL then 1 - gladko(TE + 0.06, TE + 0.30, t) else 1 - gladko(PCHA + 0.10, PCHA + 0.32, t)
		local g = 2.5 * zanika * (1 + 0.5 * impuls(t, PALI, 9))
		local pil = if GOL then r.p else PK
		local nr = self:_bialy(1, Q, Q:Lerp(PK, udzial(PALI, PALI + 0.08, t)), g, t)
		if GOL and t > PCHA then self:_bialy(nr, PK, pil, g, t) end
	end
end

---------------------------------------------------------------- 4. GOL: gwiazda barw z siatki, łuk tęczy nad bramką, deszcz klejnotów
local STECZY = 2.65
function M:_tecza(t, r)
	local e = t - TE
	if not GOL or e < 0 then return end
	local roj, prawo = self.roj, r.prawo
	local ku = r.kcf.Position - T
	local s = T + ku.Unit * 2.6
	local gora = prawo:Cross(-ku.Unit)
	if e < 0.95 then
		for i = 1, 12 do
			local a = i / 12 * TAU + 0.26 + 0.16 * (los(i, 7) - 0.5) + 0.25 * e
			local kier = prawo * cos(a) + gora * sin(a)
			local w = wybija(e, 0.010 * (i % 4), 0.16)
			local dl = (if i % 2 == 0 then 9.2 else 6.6) * (0.9 + 0.25 * los(i, 8))
			if kier.Y < -0.05 then dl = min(dl, (s.Y - 0.3) / -kier.Y) end
			local od = 0.7 + dl * 1.05 * gladko(0.30, 0.92, e) -- promień odrywa się od środka i ucieka na zewnątrz
			self:_promien(i, s + kier * od, s + kier * max(od, 0.7 + dl * w * (1 + 0.35 * gladko(0.3, 0.9, e))), 2.3 * w * (1 - gladko(0.45, 0.94, e)), prawo)
		end
	end
	local zgas = GASNIE
	-- łuk stoi za bramką dokładnie z punktu widzenia kamery (ten sam kąt co ostatnie ujęcia w init.luau), a jego stopy chowają się w murawie
	local d = self.skad
	local fi = math.atan2(-d:Dot(BX), -d:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local luk = BRAMA * CF(-6.4 * sin(psi), -1.4, -5.6) * KAT(0, 0.35 * psi, 0)
	for i, k in self.tecza do
		local od = 0.24 + 0.075 * (i - 1)
		local w = wybija(e, od, 0.30) * (1 - gladko(zgas + 0.07 * (i - 1), zgas + 0.40 + 0.07 * (i - 1), t))
		local staw = STAW["Tecza" .. i] * STECZY
		local cf = luk * CF(staw * V3(1, mix(0.7, 1, min(1, w)), 1))
		self:_poloz(k, STECZY * w, cf)
		self:_poloz(self.pasy[i], STECZY * w, cf)
		local p = luk * (staw + V3(0, 0, 0.6))
		if e > od and e < od + 0.8 then Mix.wybuch(roj, 4, p, e - od - 0.05, { zas = 2.4, zyc = 0.6, bok = 0.40, spad = 5, ziarno = 90 + i, ton = WSZYSTKIE }) end
		if t > zgas then Mix.wybuch(roj, 5, p, t - zgas - 0.10 - 0.07 * (i - 1), { zas = 2.6, zyc = 0.7, bok = 0.42, spad = 9, ziarno = 100 + i, ton = WSZYSTKIE }) end
	end
	for i, k in self.klejnoty do -- wylatują z bramki, spadają, raz się odbijają i leżą na murawie
		local a, b, c = los(i, 91), los(i, 92), los(i, 93)
		local q = e - 0.05 - 0.25 * los(i, 94)
		if q > 0 then
			local sk = mix(1.1, 1.8, c)
			local ziemia = 0.3 * sk
			local vy = mix(8, 14, b)
			local y = skoki(4.4, vy, 17, ziemia, q, 0.35)
			local lad = 1 - gladko(0.9, 2.2, q)
			local x = wyjscie(min(1, q / 2.2), 2)
			local bok = ((i - 0.5) / #self.klejnoty - 0.5) * 19 + 1.2 * (a - 0.5) -- równo rozstawione, żeby nie wpadały na siebie
			local p = BRAMA * V3(bok * x + HIT.X * (1 - x), y, mix(-2.5, mix(1.5, 7.5, los(i, 95)), x))
			self:_poloz(k, sk * min(1, q * 9) * (1 - gladko(zgas - 0.1 + 0.05 * i, zgas + 0.3 + 0.05 * i, t)), CF(p) * BRAMA.Rotation * KAT(5 * q * lad * (a - 0.5), 4 * min(q, 1.6) + i, 4 * q * lad * (c - 0.5)))
		end
	end
	-- iskry wolno opadają pod łukiem, dopóki stoi tęcza
	if e > 0.8 and t < 15.0 then
		for i = 1, 14 do
			local a, b, c = los(i, 111), los(i, 112), los(i, 113)
			local x = (e - 0.8) / mix(1.9, 2.8, a) + b
			local q = x % 1
			local p = BRAMA * V3((los(i, 114 + x // 1) - 0.5) * 17 + 0.4 * sin(t * 2 + i), 10 * (1 - q) + 0.2, mix(-3, 5, c))
			roj:grupa(p)
			roj:kostka(p, mix(0.22, 0.36, c) * gladko(0, 0.12, q) * (1 - gladko(0.9, 1, q)) * gladko(0.8, 1.3, e) * (1 - gladko(14.1, 14.9, t)), 1 + i % 8)
		end
	end
end

-- (gol) droga powrotna: piłka sunie po promieniu, który odbija się od ostatniego lustra
function M:_powrot(t)
	if not GOL or t < NIES0 - 0.4 or t > NIES1 + 0.5 then return end
	local A, B, C = L.P(wSiatce(NIES0) - Y * 0.55), L.P(ODBICIE - Y * 0.55), L.P(C0 - Y * 0.55)
	local w = wybija(t, NIES0 - 0.35, 0.30) * (1 - gladko(14.42, 14.62, t))
	local nn = ((A - B).Unit + (C - B).Unit).Unit
	self:_poloz(self.lustra[1], 1.3 * w, tafla(B + Y * 0.95 - nn * 1.3, nn))
	local x = udzial(NIES0, NIES1, t)
	x = x * x * (3 - 2 * x)
	local d1, d2 = (B - A).Magnitude, (C - B).Magnitude
	local glowa = if x < 0.45 then d1 * x / 0.45 else d1 + d2 * (x - 0.45) / 0.55
	local ogon = 12 * (1 - gladko(NIES1 - 0.2, NIES1 + 0.3, t))
	for i = 1, 6 do
		for j = 0, 1 do -- dwanaście kawałków, barwy jedna za drugą
			local nr = (i - 1) + 6 * j
			local d = glowa - ogon * (nr + 0.5) / 12
			if d > 0.5 then
				local g = 1.5 * (1 - (nr + 0.5) / 12) ^ 0.6
				local function na(s) return if s < d1 then A:Lerp(B, max(0, s) / d1) else B:Lerp(C, min(1, (s - d1) / d2)) end
				local h = ogon / 24
				local a, b = na(d - h), na(d + h)
				if (b - a).Magnitude > 0.1 then self:_belka(j, i, V3(g, g, (b - a).Magnitude / 1.2 + 0.05), wzdluz(a, b)) end
			end
		end
	end
end

local UDERZENIA = { -- chwila, miejsce, oś, promień, kostek, dokąd lecą
	{ PRZEBICIE, KB, F + Y * 0.3, 4.4, 18, F * 4 + Y },
	{ KON, PK, BZ + Y * 0.25, 5.6, 22, BZ * 2.2 + Y * 1.2 },
	{ PCHA, PK, BZ + Y * 0.2, 4.6, 22, BZ * 2 + Y * 1.5 },
	{ if GOL then TE else 99, T, BZ + Y * 0.15, 6.6, 20, BZ * 3.5 + Y },
}
function M:ustaw(t, r)
	self.klatka += 1
	local d2 = t - TE
	local gol = GOL and d2 >= 0
	local br, roj = self.sc.bramka, self.roj
	self.skad = ((PK - L.P(B0)) * POZIOM).Unit -- skąd na boisku przyleciała piłka
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	-- jedna barwa: Bramka:swiec pamięta samo natężenie, więc barwa zmieniana w czasie by się zacięła
	br:swiec(if gol then gladko(0, 0.35, d2) * (1 - gladko(GASNIE, GASNIE + 0.8, t)) else 0, ZLOTO)
	roj:zacznij()
	if t < 1.0 or t >= PRZEBICIE + 0.42 and t < 9.3 or t > PCHA + 1.3 then self.krysztal:schowaj() end
	if t < PRZEBICIE + 1 then self:_kata(t, r) end
	self:_lot(t, r)
	L.naBoisku(function()
		self:_ognisko(t, r)
		self:_tecza(t, r)
	end)
	self:_powrot(t)
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.3 then
			local x = e / 0.55
			if x < 1 then
				Mix.pierscien(roj, 18, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.72 * (1 - gladko(0.35, 1, x)), function(_, j) return (j - 1) // 3 + 1 end, { kat = 4 })
			end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.9, bok = 0.50, kier = z[6], ziarno = i, ton = WSZYSTKIE })
		end
	end
	-- piłka bieleje od światła i krąży przy niej kilka barwnych kostek
	local jasna = if t < U1 then gladko(SWIATLO, SWIATLO + 0.3, t) elseif GOL then 1 - gladko(TE + 0.6, TE + 1.6, t) else 1 - gladko(PCHA, PCHA + 0.3, t)
	if t < KON then Mix.aura(roj, 6, r.p, 1.55, 3.2 * t, 0.30, function(_, i) return i end, jasna) end
	roj:skoncz()
	self:_zgas()
	self.lampaZ.CFrame = L.W(CF(r.p + V3(0, 1.0, 1.4)))
	local bs = 0
	for _, z in { { SKLAD, 0.7 }, { SWIATLO, 1.3 }, { U1, 1.8 }, { KON, 1.4 }, { PCHA, 1.4 }, { if GOL then TE else 99, 1.8 } } do
		local e = t - z[1]
		if e > -0.03 and e < 1 then bs = max(bs, z[2] * min(1, (e + 0.03) * 24) * exp(-6 * max(0, e))) end
	end
	self.lampa.Brightness = 0.8 * jasna + bs
end

local function krawedz(d, szybko) return if d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end
function M:sila(t)
	local s = 0.22 * gladko(SWIATLO - 0.1, SWIATLO, t) * (1 - gladko(PCHA, PCHA + 0.3, t)) -- mocniejszy blask zalewa w grze szczegóły (próba w Studio 26.12)
	for _, z in { { SKLAD, 0.35, 7 }, { SWIATLO, 0.5, 7 }, { U1, 0.5, 8 }, { KON, 0.8, 10 }, { PCHA, 0.6, 9 }, { if GOL then TE else 99, 1, 9 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * krawedz(e, z[3])) end
	end
	return s
end
return M
