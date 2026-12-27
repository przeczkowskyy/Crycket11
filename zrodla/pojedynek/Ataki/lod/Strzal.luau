--!native
--!optimize 2
-- STRZAŁ „FROST COMET”: kotek tupie, z murawy wyrasta lodowa gwiazda, piłka obrasta kryształami i leci jak meteor po drodze z lodu, a za nią z ziemi
-- wybijają kolce. Uderzenie zamraża obronę. Gol: lód pęka na kostki, za bramką wyrasta korona kryształów, bramka marznie i pada śnieg.
-- Obrona: lód pęka na łapach bramkarza, a piłka gubi kryształy. Wszystko z kostek: rzeźby robi modele/skille/lod.py, resztę Mix.luau.
-- Umowa jest w KONTRAKT.md. Z obrony strzał bierze tylko lapy(t), nadgarstki(t), tulow(t) i BRYLA.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Kot = require(script.Parent.Kot)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneLodu)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local X, Y, ZERO = Vector3.xAxis, Vector3.yAxis, Vector3.zero
local TAU = 2 * pi
-- lód od najjaśniejszego: 1 biel, 2 szron, 3–4 cyjan, 5 błękit, 6 głębia
local TONY = { RGB(255, 255, 255), RGB(214, 245, 255), RGB(140, 224, 255), RGB(74, 184, 250), RGB(40, 126, 232), RGB(26, 82, 196) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili kometa siłuje się z obroną
local TE = if GOL then Czas.U2 else Czas.SM -- siatka albo koniec komety w łapach
local TUP = Kot.TUP -- łapa kotka uderza w murawę
local GWIAZDA = TUP + 0.10 -- lód dochodzi do piłki i wybucha gwiazdą
local TOPI = 14.05 -- (gol) korona i sople zaczynają maleć
local RP, B0, T, F, R, O, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.O, U.PK, U.HIT, U.BRAMA
local BX, BZ = BRAMA.XVector, BRAMA.ZVector
local Obr -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna

---------------------------------------------------------------- tor komety: wznosi się po lodowej drodze, zawisa i spada na obronę jak meteor (PK), po golu dalej do siatki
local TOR, KROK, DT, DK = {}, 0.25, 0, 0
do
	local function po(x, y) return V3(mix(B0.X, PK.X, x), y, mix(B0.Z, PK.Z, x)) end
	local W = { B0 - F * 3 - Y * 1.2, B0, po(0.24, 3.6), po(0.52, 6.7), po(0.80, 7.3), PK, T, T + (T - PK) }
	local surowe, dl = {}, { 0 }
	for i = 2, #W - 2 do
		local a, b, c, d = W[i - 1], W[i], W[i + 1], W[i + 2]
		for q = 0, 59 do
			local x = q / 60
			table.insert(surowe, 0.5 * (2 * b + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * x * x + (3 * b - a - 3 * c + d) * x ^ 3))
		end
	end
	table.insert(surowe, T)
	for i = 2, #surowe do dl[i] = dl[i - 1] + (surowe[i] - surowe[i - 1]).Magnitude end
	DT, DK = dl[#dl], dl[4 * 60 + 1]
	local i = 1
	for q = 0, DT // KROK do
		local s = q * KROK
		while dl[i + 1] < s do i += 1 end
		TOR[q] = surowe[i]:Lerp(surowe[i + 1], (s - dl[i]) / (dl[i + 1] - dl[i]))
	end
	TOR[#TOR + 1] = T
end
local function tor(s)
	local x = math.clamp(s / KROK, 0, #TOR)
	local i = min(#TOR - 1, x // 1)
	return TOR[i]:Lerp(TOR[i + 1], x - i)
end
local function tau(t) return if t <= PCHA then min(t, KON) else KON + min(t, TE) - PCHA end -- podczas siłowania stoi, potem biegnie dalej
local LOT = { { 2.75, -0.33 }, { U1, 0 }, { 3.45, 0.28 }, { 3.90, 0.53 }, { 4.35, 0.68 }, { 4.68, 0.78 }, { KON, 1 }, { 5.2, 1.18 } } -- mocny start, zawis na szczycie, spadek
local function droga(u)
	if u <= KON then return DK * math.clamp(klucze(LOT, u, 2), 0, 1) end
	return DK + (DT - DK) * udzial(KON, KON + TE - PCHA, u) ^ 1.25
end
local function kiedy(s) -- w której chwili lotu piłka mija miejsce s
	local a, b = U1, KON
	for _ = 1, 18 do
		local c = (a + b) / 2
		if droga(c) < s then a = c else b = c end
	end
	return a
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
M.UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.85, WRACA -- (gol) piłka sunie po lodzie z bramki pod nogi strzelca
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(GWIAZDA, GWIAZDA + 0.4, t)) + 0.42 * sin(pi * udzial(GWIAZDA - 0.02, GWIAZDA + 0.30, t)), B0.Z) -- lód podbija piłkę
	elseif t <= KON then
		return tor(droga(t))
	elseif t <= PCHA then
		return PK + X * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BZ * (0.10 * sin(t * 23))
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return tor(droga(tau(t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(M.UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.9 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x * x * (3 - 2 * x)) + R * (1.1 * sin(TAU * x) * sin(pi * x))
	end
	return C + Y * skoki(0, 1.6, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { 1.0, 0 }, { 2.7, 0.5 }, { U1, 0.6 }, { U1 + 0.25, 5 }, { KON, 27 }, { PCHA, 34 }, { TE, 42 }, { TE + 0.25, 44 }, { TE + 1.4, 42 }, { TE + 2.3, 12 * pi }, { NIES0, 12 * pi }, { NIES1 + 0.1, 8 * pi }, { D, 8 * pi } }
	else { { 0, 0 }, { 1.0, 0 }, { 2.7, 0.5 }, { U1, 0.6 }, { U1 + 0.25, 5 }, { KON, 27 }, { PCHA, 34 }, { Czas.LAP, 39 }, { Czas.RZUT, 39 }, { WRACA, 46.5 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = if GOL then { { TUP, 0.10 }, { U1, 0.18 }, { KON, 0.40 }, { PCHA, 0.22 }, { TE, 0.36 } } else { { TUP, 0.10 }, { U1, 0.18 }, { KON, 0.40 }, { PCHA, 0.20 } }

---------------------------------------------------------------- gdzie stoją kryształy (układ sceny)
-- kryształ wzdłuż `gora` (jednostkowy); jasne lico po lewej ręce patrzącego: `prawo` to jego prawa strona
local function stoi(p, gora, prawo, skret)
	local x = prawo - gora * prawo:Dot(gora)
	x = if x.Magnitude > 0.05 then x.Unit else (Y:Cross(gora) + X * 0.01).Unit
	local cf = CFrame.fromMatrix(p, x, gora)
	return if skret then cf * KAT(0, skret, 0) else cf
end
-- lodowa gwiazda wokół piłki: osiem leżących liści i osiem niskich kolców między nimi
local LISCIE, GW = {}, {}
for i = 1, 8 do
	local a = (i - 0.5) / 8 * TAU
	LISCIE[i] = { kier = V3(cos(a), if i % 2 == 0 then 0.10 else 0.05, sin(a)).Unit, sk = (if i % 2 == 0 then 2.35 else 1.95) + 0.25 * los(i, 3), t = GWIAZDA + 0.020 * ((i * 3) % 8) }
	a += TAU / 16
	local kier = V3(cos(a), 0, sin(a))
	GW[i] = { p = V3(B0.X, 0.10, B0.Z) + kier * 1.9, kier = (kier + Y * (if i % 2 == 0 then 1.0 else 0.7)).Unit, sk = if i % 2 == 0 then 1.05 else 0.8, t = GWIAZDA + 0.10 + 0.022 * ((i * 3) % 8), prawo = kier:Cross(Y) }
end
-- liść leży: grzbiet do góry, wzrost najpierw na długość
local function lisc(p, g, sk, w)
	return V3(sk * sqrt(max(0, w)), sk * w, sk), CF(p) * CFrame.fromMatrix(ZERO, g.kier:Cross(Y).Unit, g.kier)
end
-- kolce, które wybijają z murawy za piłką, na przemian z obu stron drogi; im bliżej bramki, tym większe
local NT = 12
local ZIEMIA = {}
for i = 1, NT do
	local s = DK * mix(0.10, 0.82, (i - 0.5) / NT)
	local st = if i % 2 == 0 then 1 else -1
	ZIEMIA[i] = { s = s, st = st, bok = 1.5 + 0.9 * los(i, 21), t = kiedy(s) + 0.05, sk = mix(1.3, 2.9, i / NT) * (0.85 + 0.35 * los(i, 22)), kier = (Y + F * (0.42 + 0.2 * los(i, 23)) + R * (0.34 * st)).Unit }
end
-- korona po uderzeniu: pierścień kryształów wokół obrony, otwarty od strony kamery i bramkarza
local KORONA = {} -- azymut od strzelca (stopnie), promień x i z, wychylenie, wielkość
for i, d in { { -64, 5.0, 3.4, 52, 1.35 }, { -88, 5.0, 3.2, 47, 2.9 }, { -112, 5.2, 3.2, 38, 3.5 }, { -136, 5.0, 3.0, 26, 3.9 }, { -160, 4.4, 2.8, 14, 3.3 }, { -40, 4.8, 3.8, 62, 0.75 },
	{ 176, 3.8, 2.6, 4, 3.7 }, { 152, 4.6, 2.9, 20, 3.4 }, { 130, 5.6, 3.0, 36, 3.1 }, { 108, 6.0, 3.0, 48, 2.6 }, { 84, 5.2, 3.0, 56, 1.5 }, { 58, 5.0, 3.6, 60, 0.95 }, { 34, 4.6, 4.0, 64, 0.7 }, { -16, 4.4, 4.2, 66, 0.62 } } do
	local a = rad(d[1])
	local kier = V3(sin(a), 0, cos(a))
	local p = V3(sin(a) * d[2], 0.05, cos(a) * d[3])
	local w = rad(d[4])
	KORONA[i] = { p = V3(PK.X, 0, PK.Z) + BRAMA:VectorToWorldSpace(p), kier = BRAMA:VectorToWorldSpace((kier * sin(w) + Y * cos(w)).Unit), sk = d[5], t = KON + 0.012 * ((i * 5) % 14), f = i }
end
-- (gol) korona za bramką: wachlarz największych kryształów, dwa rzędy
local NW = 12
local WACHLARZ = {}
for i = 1, NW do
	local tyl = i > 7
	local x = if tyl then (i - 10) / 2 else (i - 4) / 3 -- −1…1
	local f = rad((if tyl then 34 else 58) * x)
	WACHLARZ[i] = {
		p = BRAMA * V3(HIT.X + (if tyl then 5.4 else 7.6) * x, 0.05, (if tyl then -6.2 else -4.7) + (if abs(x) > 0.9 and not tyl then 2.6 else 0)),
		kier = BRAMA:VectorToWorldSpace(V3(sin(f), cos(f), if tyl then -0.10 else 0.06).Unit), sk = (if tyl then 8.2 else mix(6.2, 4.8, abs(x))) * (0.9 + 0.2 * los(i, 31)), t = TE + 0.02 + 0.05 * abs(x) + (if tyl then 0.06 else 0),
	}
end
-- kryształy na piłce: przed kopnięciem jeż, w locie i siłowaniu lotka z kolców odchylonych do tyłu; w środku widać piłkę
local NK = 9
local function jez(i) -- kierunek kolca, gdy piłka stoi
	local a = i / NK * TAU + 0.4
	return V3(cos(a), if i % 3 == 0 then 1.9 elseif i % 3 == 1 then 0.95 else 0.55, sin(a)).Unit
end

---------------------------------------------------------------- budowa
local ZIMNO = RGB(150, 226, 255)
local OS = CFrame.lookAlong(ZERO, F) -- kostki stoją równo z kierunkiem strzału
local CELA = 2.75 -- długość kawałka lodowej drogi na boisku
local SKOCZNIA = 0.80 * DK -- tu piłka odrywa się od drogi
local ND = 8 -- tyle kawałków widać naraz
local NP = 12 -- płatków śniegu
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	local s = setmetatable({ sc = sc }, M)
	local function bryly(n, f)
		local t = {}
		for i = 1, n do
			local m = f(i)
			m.Transparency, m.Parent = 1, dom
			t[i] = { m = m, b = m.Size, wl = false }
		end
		return t
	end
	local function z(...) -- kolejne części biorą kształty z listy po kolei
		local nazwy = { ... }
		return function(i)
			local n = nazwy[(i - 1) % #nazwy + 1]
			local m = Mix.czesc(Dane, n):Clone()
			m.Name = n
			return m
		end
	end
	s.roj = Mix.roj(dom, 130, TONY, { obr = OS })
	s.kolce = bryly(14, z("KolecA", "KolecB")) -- gwiazda, potem korona
	s.kolce2 = bryly(12, z("KolecB", "KolecA")) -- kolce za piłką, po golu wachlarz za bramką
	s.jez = bryly(NK, z("KolecA", "KolecA", "Krysztal"))
	s.droga = bryly(ND, z("Droga1", "Droga2", "Droga3"))
	s.pazury = bryly(6, z("Krysztal"))
	s.narosty = bryly(5, z("KolecB", "Krysztal"))
	s.obrecze = bryly(2, z("Obrecz"))
	s.platki = bryly(NP, z("Platek2", "Platek1", "Platek2"))
	s.sople = if GOL then bryly(1, z("Sople"))[1] else nil
	s.liscie = bryly(8, z("Lisc")) -- gwiazda pod piłką, potem pod obroną i przed bramką
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- zimne światło komety na kotku i na obronie
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(130, 214, 255), 15, 0, false, s.lampaZ
	s.lampa = l
	return s
end

local function poloz(k, skala, cf) -- cf już na boisku; skala: liczba albo Vector3; poniżej 0,02 znika
	local jest = (if type(skala) == "number" then skala else skala.Y) > 0.02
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
	for _, g in { self.kolce, self.kolce2, self.jez, self.droga, self.pazury, self.narosty, self.obrecze, self.platki, self.liscie, { self.sople } } do for _, k in g do poloz(k, 0) end end
	self.lampa.Brightness = 0
end

-- kryształ wybija: szybko, z lekkim przestrzeleniem
local function wybija(t, od, ile) return sprezyscie(udzial(od, od + (ile or 0.26), t)) end
-- kryształ odlatuje: e = sekundy od pęknięcia; zwraca wielkość i miejsce
local function odlot(cf, sk, e, od, sila, i, zyc)
	zyc = zyc or 0.75
	local a, b = los(i, 41), los(i, 42)
	local kier = cf * V3(0, 1.1 * sk, 0) - od
	kier = (if kier.Magnitude > 0.1 then kier.Unit else Y) + Y * 0.35
	local p = kier * (sila * (0.7 + 0.6 * a) * (1 - exp(-2.6 * e)) / 2.6) - Y * (5 * e * e)
	return sk * (1 - gladko(0.25, 1, e / (zyc * (0.8 + 0.4 * b)))), CF(p) * cf * KAT((a - 0.5) * 5 * e, (b - 0.5) * 4 * e, (0.5 - a) * 5 * e)
end
local function krawedz(d, szybko) return if d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end

---------------------------------------------------------------- jedna chwila
-- 1. ZAPOWIEDŹ: lód biegnie od łapy do piłki, wybucha gwiazdą i pęka przy kopnięciu
function M:_gwiazda(t, r)
	local roj = self.roj
	if t < KON - 0.3 then
		for i, g in LISCIE do
			local sk, cf = lisc(V3(B0.X, -0.12, B0.Z) + g.kier * 0.95, g, g.sk, wybija(t, g.t, 0.34))
			cf = L.W(cf)
			if t > U1 then
				local m
				m, cf = odlot(cf, 1, t - U1, L.P(B0 - F * 1.4 - Y * 0.8), 10, i + 10, 0.8)
				sk *= m
			end
			poloz(self.liscie[i], sk, cf)
		end
	end
	for i, g in GW do
		local cf = L.W(stoi(g.p, g.kier, g.prawo))
		local sk = g.sk * wybija(t, g.t)
		if t > U1 + 0.03 then sk, cf = odlot(cf, g.sk, t - U1 - 0.03, L.P(B0 - F * 1.4 - Y * 0.6), 9, i, 0.6) end
		if t < U1 + 0.9 then poloz(self.kolce[i], sk, cf) end
	end
	if t < U1 + 0.9 then for i = #GW + 1, #self.kolce do poloz(self.kolce[i], 0) end end -- reszta korony: poprzednia scena mogła się urwać w środku siłowania (SKIP, dogrywka)
	if t > TUP and t < TUP + 1.0 then -- od łapy do piłki: rząd kryształków z kostek
		for i = 1, 7 do
			local x = (i - 0.5) / 7
			local w = wybija(t, TUP + 0.014 * i, 0.14) * (1 - gladko(TUP + 0.45, TUP + 0.9, t))
			local p = B0 - F * mix(3.1, 0.9, x) + R * (0.22 * (if i % 2 == 0 then 1 else -1))
			roj:grupa(p)
			for j = 1, 2 do roj:kostka(V3(p.X, (0.16 + 0.34 * (j - 1)) * w, p.Z), (if j == 1 then 0.46 else 0.26) * w, if j == 1 then 3 + i % 2 else 1) end
		end
		local lapa = B0 - F * 3.1 + Y * 0.1
		Mix.wybuch(roj, 12, lapa, t - TUP, { zas = 2.4, zyc = 0.55, bok = 0.30, spad = 9, ziarno = 21, ton = { 1, 2, 3 } })
		Mix.wybuch(roj, 14, V3(B0.X, 0.2, B0.Z), t - GWIAZDA, { zas = 3.6, zyc = 0.7, bok = 0.34, spad = 8, ziarno = 22, kier = Y * 2.2, ton = { 1, 3, 2, 4 } })
	end
end

-- 2. KRYSZTAŁY NA PIŁCE i lodowa droga za nią (miejsca liczone już na boisku, więc kształt jest ten sam z każdej odległości)
function M:_kometa(t, r)
	local p = L.P(r.p)
	local glowa = droga(tau(t))
	local n = (L.P(tor(min(DT, glowa + 0.35))) - L.P(tor(max(0, glowa - 0.35)))).Unit -- kierunek lotu
	if t < U1 then n = (L.P(B0 + F) - L.P(B0 - F)).Unit end
	local u = (if abs(n.Y) < 0.95 then Y else X):Cross(n).Unit
	local v = n:Cross(u)
	local leci = gladko(U1 - 0.02, U1 + 0.22, t)
	local d2 = t - TE
	local prawo = L.obrot(r.p) * r.prawo
	local uderz = if t > KON then exp(-5 * (t - KON)) else 0
	local rozeta = gladko(KON - 0.02, KON + 0.16, t) * (1 - gladko(PCHA, PCHA + 0.2, t))
	for i, k in self.jez do
		local rosnie = 2.00 + 0.075 * ((i * 4) % NK) -- kryształy wyrastają jeden po drugim
		local dlugi = if i % 3 == 0 then 1.75 elseif i % 3 == 1 then 1.75 else 1.38
		local sk = dlugi * mix(0.70, 1, leci) * wybija(t, rosnie, 0.30) * (1 + 0.05 * sin(t * 21 + i * 2.3) * leci + 0.22 * uderz)
		local a = i / NK * TAU + 1.5 * (min(t, KON) - U1) + 0.25 * (max(KON, min(t, PCHA)) - KON)
		local e = u * cos(a) + v * sin(a)
		local kat = rad(mix(if i % 3 == 2 then 52 else 33, if i % 3 == 2 then 104 else 74, rozeta) + 14 * uderz + 2.5 * sin(t * 17 + i * 1.7)) -- od osi lotu; w siłowaniu otwierają się w rozetę, w środku widać piłkę
		local kier = (L.obrot(B0) * jez(i)):Lerp(e * sin(kat) - n * cos(kat), leci).Unit
		local cf = stoi(p + kier * 0.25 + e * (0.42 * leci), kier, r.prawo)
		if t > TE - (if GOL then 0 else 0.02) then -- siatka albo łapy: kryształy odpadają od piłki
			sk, cf = odlot(cf, sk, max(0, d2), p + n * 1.2, 9, i + 20, 0.8)
		end
		if t < TE + 1.1 then poloz(k, sk, cf) else poloz(k, 0) end
	end

	-- droga: komórki co CELA studów boiska liczone od miejsca kopnięcia; kawałek wyrasta tuż za piłką i stoi, a najstarszy znika
	if t < U1 or t > KON + 0.2 then
		for _, k in self.droga do poloz(k, 0) end
		return
	end
	local NS = 60
	local S, dl, ost = {}, {}, L.P(tor(0))
	S[0], dl[0] = 0, 0
	for i = 1, NS do -- długość drogi na boisku
		local s = DT * i / NS
		local q = L.P(tor(s))
		S[i], dl[i], ost = s, dl[i - 1] + (q - ost).Magnitude, q
	end
	local function gdzie(x) -- punkt toru x studów boiska od kopnięcia
		x = math.clamp(x, 0, dl[NS])
		local a, b = 0, NS
		while b - a > 1 do
			local c = (a + b) // 2
			if dl[c] <= x then a = c else b = c end
		end
		return tor(mix(S[a], S[b], (x - dl[a]) / max(1e-4, dl[b] - dl[a])))
	end
	local g = 0
	do
		local i = min(NS - 1, (glowa / DT * NS) // 1)
		g = mix(dl[i], dl[i + 1], glowa / DT * NS - i)
	end
	-- droga kończy się na szczycie jak skocznia: piłka spada z niej sama, a kawałki kruszą się od najstarszego; w siłowaniu nic nie zasłania
	local ile = (ND - 1.4) * (1 - gladko(4.45, 5.12, t))
	local x = SKOCZNIA / DT * NS
	local ostatnia = mix(dl[x // 1], dl[x // 1 + 1], x % 1) / CELA - 1
	local n0 = g // CELA
	for j = 0, ND - 1 do
		local c = n0 - j -- numer komórki
		local k = self.droga[c % ND + 1]
		local od = g - (c + 0.5) * CELA -- jak daleko za piłką jest środek kawałka
		local w = if c < 0 or c > ostatnia then 0 else sprezyscie(udzial(-0.2, 2.6, od - 0.5)) * (1 - gladko(ile - 1.2, ile, od / CELA))
		if w > 0.02 then
			local a, b = L.P(gdzie(c * CELA)), L.P(gdzie((c + 1) * CELA))
			local z = (b - a).Unit
			local bok = z:Cross(Y)
			bok = if bok.Magnitude > 0.05 then bok.Unit else r.prawo
			local spod = bok:Cross(z) -- pod piłką
			local q = (a + b) / 2 - spod * 0.95
			poloz(k, V3(3.2 * mix(0.5, 1, w), 3.2 * w, 3.7), CFrame.fromMatrix(q, bok, spod))
		else
			poloz(k, 0)
		end
	end
end

-- 3. KOLCE Z MURAWY za piłką
function M:_ziemia(t, r)
	if t > KON + 0.75 then
		for _, k in self.kolce2 do poloz(k, 0) end
		return
	end
	for i, g in ZIEMIA do
		local w = if t < g.t then 0 else wybija(t, g.t, 0.22) * (1 - gladko(KON + 0.02 + 0.02 * i, KON + 0.35 + 0.02 * i, t))
		if w > 0.02 then
			local q = tor(g.s)
			local p = L.P(V3(q.X, 0, q.Z))
			local obr = L.obrot(q)
			poloz(self.kolce2[i], g.sk * w, stoi(p + obr * (R * (g.st * g.bok)) - Y * 0.1, obr * g.kier, r.prawo))
		else
			poloz(self.kolce2[i], 0)
		end
		Mix.wybuch(self.roj, 4, V3(tor(g.s).X, 0.1, tor(g.s).Z) + R * (g.st * g.bok), t - g.t, { zas = 1.6, zyc = 0.5, bok = 0.30, spad = 8, kier = Y * 1.8, ziarno = 30 + i, ton = { 1, 3, 2 } })
	end
end

-- 4. ZAMROŻENIE: korona wokół obrony, obręcze na łapach, pazury wokół piłki i narosty, które pełzną po bryle; przy PCHA wszystko pęka
function M:_zamrozenie(t, r)
	if t < KON - 0.02 then
		if t > U1 + 0.9 then for _, g in { self.kolce, self.liscie } do for _, k in g do poloz(k, 0) end end end
		for _, g in { self.pazury, self.narosty, self.obrecze } do for _, k in g do poloz(k, 0) end end
		return
	end
	local e = t - PCHA -- od pęknięcia
	local skad = PK - F * 0.5
	local tz = min(t, PCHA)
	local boj = gladko(5.5, 6.4, t) * (1 - gladko(10.0, 10.7, t)) -- w siłowaniu lód rośnie i drży; scena leci tu trzy razy szybciej, więc wolniej
	for i, g in KORONA do
		local sk = g.sk * wybija(t, g.t, 0.30) * (1 + boj * 0.05 * sin(t * 2.6 + g.f * 1.9) + 0.10 * gladko(PCHA - 0.45, PCHA, t))
		local cf = L.W(stoi(g.p, g.kier, BX))
		if e > 0 then sk, cf = odlot(cf, sk, e, skad, 16, i, if GOL then 0.72 else 0.95) end
		poloz(self.kolce[i], if e > 1.2 then 0 else sk, cf)
	end
	local lapy = Obr.lapy(tz)
	for i, k in self.pazury do
		local l = lapy[(i - 1) % 2 + 1]
		local a = i / 6 * TAU + 0.35
		local kier = (l.XVector * cos(a) + l.YVector * sin(a) + l.ZVector * 0.55).Unit
		local sk = 1.75 * wybija(t, KON + 0.10 + 0.05 * i, 0.35) * (1 + 0.45 * gladko(6, 10, t))
		local cf = L.W(stoi(l.Position + kier * 0.7, kier, BX))
		if e > 0 then sk, cf = odlot(cf, sk, e, skad, 12, i + 40, 0.8) end
		poloz(k, if e > 1 then 0 else sk, cf)
	end
	local nad = Obr.nadgarstki(tz)
	for i, k in self.obrecze do
		local q = nad[i]
		local w = if q then wybija(t, KON + 0.16 + 0.07 * i, 0.40) * (1 - gladko(0, 0.10, e)) else 0
		if w > 0.02 then
			local s = (2 * q.bok + 0.14) / 0.8
			poloz(k, V3(s * mix(0.85, 1, w), min(s, 1.6 * q.dl) * w, s * mix(0.85, 1, w)), L.W(q.cf))
		else
			poloz(k, 0)
		end
	end
	local tu, bryla = Obr.tulow(tz), Obr.BRYLA
	for i, k in self.narosty do -- lód pełznie: kolejne narosty na brzegach bryły, każdy od swojej chwili
		local d = ({ { -0.5, 0.10, 0.45 }, { 0.5, -0.05, 0.45 }, { -0.42, 0.48, 0.3 }, { 0.44, 0.44, 0.3 }, { -0.46, -0.30, 0.5 } })[i]
		local od = 5.35 + 0.75 * i
		local kier = tu:VectorToWorldSpace(V3(d[1] * 2, d[2] * 1.4 + 0.25, d[3])).Unit
		local sk = 0.24 * min(8, max(bryla.X, bryla.Y)) * wybija(t, od, 1.1)
		local cf = L.W(stoi(tu * V3(d[1] * bryla.X * 0.9, d[2] * bryla.Y * 0.9, d[3] * bryla.Z * 0.9), kier, BX))
		if e > 0 then sk, cf = odlot(cf, sk, e, skad, 11, i + 60, 0.8) end
		poloz(k, if e > 1 then 0 else sk, cf)
	end
	-- odpryski w siłowaniu: co chwilę pęka inny kryształ
	for j = 0, 1 do
		local okres = 0.95
		local q = (t - 5.4) / okres + j / 2
		local nr = q // 1
		local t0 = (nr - j / 2) * okres + 5.4
		if t0 > 5.3 and t0 < PCHA - 0.5 then
			local g = KORONA[(nr * 5 + j * 3) % 12 // 1 + 1]
			Mix.wybuch(self.roj, 7, g.p + g.kier * (1.1 * g.sk), t - t0, { zas = 1.9, zyc = 0.7, bok = 0.36, spad = 5, ziarno = nr + 50 * j, ton = { 1, 3, 2, 4 } })
		end
	end
	Mix.wybuch(self.roj, if GOL then 32 else 30, PK, e, { zas = 6.4, zyc = 1.05, bok = 0.62, spad = 8, kier = (if GOL then F * 1.5 else BZ * 2.2) + Y * 1.6, ziarno = 7, odRazu = true, ton = { 3, 1, 4, 2, 5, 1 }, skad = function(i)
		return V3((los(i, 71) - 0.5) * 4.6, (los(i, 72) - 0.5) * 4, (los(i, 73) - 0.5) * 2.4)
	end })
end

-- 5. PO GOLU: wachlarz kryształów za bramką, sople na poprzeczce, śnieg
function M:_zima(t, r)
	if not GOL then return end
	local d = t - TE
	if d < -0.02 then poloz(self.sople, 0) return end
	for i, g in WACHLARZ do
		local w = wybija(t, g.t, 0.34) * (1 - gladko(TOPI + 0.05 * (i % 5), TOPI + 0.85 + 0.05 * (i % 5), t))
		poloz(self.kolce2[i], g.sk * w * (1 + 0.012 * sin(t * 2.2 + i)), L.W(stoi(g.p - Y * (0.8 * (1 - w)), g.kier, BX)))
	end
	local s = wybija(t, TE + 0.10, 0.5) * (1 - gladko(TOPI - 0.1, TOPI + 0.9, t))
	poloz(self.sople, V3(2.06, 2.3 * s, 2.06), L.W(BRAMA * CF(0, 7.58, -0.20)))
end

-- 6. PŁATKI: krążą nad gwiazdą, sypią się z komety, po golu padają z nieba (po obronie tylko kilka zostaje w powietrzu)
function M:_platki(t, r)
	local rot = r.naKamere.Rotation
	for i, k in self.platki do
		local a, b, c = los(i, 81), los(i, 82), los(i, 83)
		local p, w = ZERO, 0
		if t < U1 + 0.25 then
			local f = i / NP * TAU + 0.7 * t
			local ro = mix(2.6, 4.4, b)
			w = gladko(0.75 + 0.07 * i, 1.15 + 0.07 * i, t) * (1 - gladko(U1 - 0.05, U1 + 0.2, t)) * mix(0.62, 1.05, c)
			p = V3(B0.X + cos(f) * ro, mix(0.5, 1.6 + 3.6 * a, gladko(0.75 + 0.07 * i, 2.5, t)) + 0.25 * sin(t * 2.4 + i * 1.9), B0.Z + sin(f) * ro)
		elseif t < 6.2 then
			local t0 = U1 + 0.12 + 1.75 * (i - 0.5) / NP
			local x = (t - t0) / (0.85 + 0.35 * b)
			if x > 0 and x < 1 then
				p = tor(droga(t0)) + (R * (a - 0.5) + Y * (c - 0.35) + F * 0.15 * b) * (5.4 * wyjscie(x, 2)) - Y * (1.6 * x * x)
				w = sin(pi * x) ^ 0.6 * mix(0.8, 1.25, c)
			end
		elseif GOL and t > TE + 0.38 or not GOL and t > PCHA + 0.1 then
			local od = if GOL then TE + 0.38 else PCHA + 0.1 -- po golu dopiero, gdy korona się rozleci: mniej części naraz
			local okres = mix(2.6, 3.6, a)
			local x = (t - od) / okres + (if GOL then b else 0)
			local y0 = if GOL then 11.5 else 2.5 + 7 * (0.618 * i % 1)
			local q = x % 1
			if GOL or x < 1 then
				p = BRAMA * V3((((i - 0.5) / NP + 0.31 * (x // 1)) % 1 - 0.5) * (if GOL then 19 else 13) + 0.8 * sin(t * 1.5 + i), mix(y0, 0.4, q), mix(-1, 7.5, c))
				w = gladko(0, 0.10, q) * (1 - gladko(0.88, 1, q)) * mix(0.9, 1.5, c) * gladko(od, od + 0.4, t) * (1 - gladko(14.2, 15.0, t))
			end
		end
		if p.Y < 0.4 then p = V3(p.X, 0.4, p.Z) end
		poloz(k, w, CF(L.P(p)) * (L.obrot(p) * rot) * KAT(0, 0.5 * sin(t * 1.8 + 2 * i), (a - 0.5) * 1.2 + 0.5 * t * (if i % 2 == 0 then 1 else -1)))
	end
end

local UDERZENIA = { -- chwila, miejsce, oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.6, 18, F * 4 + Y },
	{ KON, PK, BZ + Y * 0.25, 5.6, 26, BZ * 2.2 + Y * 1.2 },
	{ if GOL then TE else 99, T, BZ + Y * 0.15, 6.4, 22, BZ * 3.5 + Y },
}
function M:ustaw(t, r)
	local d2 = t - TE
	local gol = GOL and d2 >= 0
	local br, roj = self.sc.bramka, self.roj
	br:ustaw(HIT, if gol then klucze(M.UGI, t, 2) else 0, if gol then 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then gladko(0, 0.35, d2) * (1 - gladko(TOPI, TOPI + 0.9, t)) else 0, ZIMNO) -- oszroniona bramka
	roj:zacznij()
	self:_gwiazda(t, r)
	self:_kometa(t, r)
	if not gol then self:_ziemia(t, r) end
	self:_zamrozenie(t, r)
	self:_zima(t, r)
	self:_platki(t, r)
	-- gwiazda pod obroną: wybija przy uderzeniu, rośnie przez całe siłowanie, po golu sięga najdalej
	if t >= KON - 0.02 then
		local s2 = if GOL then 1 - gladko(TOPI, TOPI + 0.9, t) else 1 - gladko(PCHA + 0.45, PCHA + 1.3, t)
		local ros = 1 + 0.35 * gladko(5.6, 10.2, t) + (if gol then 0.22 * wyjscie(udzial(0, 0.5, d2), 3) else 0)
		for i, g in LISCIE do
			local sk, cf = lisc(V3(PK.X, 0.10, PK.Z) + g.kier * 0.8, g, g.sk * ros, wybija(t, KON + 0.012 * i, 0.32) * s2)
			poloz(self.liscie[i], sk, L.W(cf))
		end
	end

	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.3 then
			local x = e / 0.55
			if x < 1 then
				Mix.pierscien(roj, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.70 * (1 - gladko(0.35, 1, x)), function(_, j) return 1 + j % 3 end, { kat = 4 })
			end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.9, bok = 0.50, kier = z[6], ziarno = i, ton = { 1, 3, 2, 4, 1, 5 } })
		end
	end
	-- szron sypie się z komety
	if t > U1 and t < KON + 0.9 then
		for i = 1, 16 do
			local a, b, c = los(i, 101), los(i, 102), los(i, 103)
			local t0 = U1 + 0.08 + (KON - U1 - 0.1) * (i - 0.5) / 16
			local x = (t - t0) / (0.55 + 0.35 * b)
			if x > 0 and x < 1 then
				local q = tor(droga(t0)) + (R * (a - 0.5) * 2 + Y * (c - 0.4) + F * 0.8) * (2.2 * wyjscie(x, 2)) - Y * (2.4 * x * x)
				roj:grupa(q)
				roj:kostka(if q.Y < 0.2 then V3(q.X, 0.2, q.Z) else q, 0.44 * min(1, x * 8) * (1 - gladko(0.4, 1, x)), 1 + i % 4)
			end
		end
	end
	-- (gol) piłka przebija lód: za nią leci smuga kostek
	if GOL and t > PCHA and t < TE + 0.5 then
		for i = 1, 12 do
			local t0 = mix(PCHA, TE, i / 12)
			local x = (t - t0) / 0.5
			if x > 0 and x < 1 then
				local q = tor(droga(tau(t0))) + (R * (los(i, 131) - 0.5) + Y * (los(i, 132) - 0.5)) * (1.0 + 2.4 * x)
				roj:grupa(q)
				roj:kostka(q, 0.62 * (1 - x) ^ 0.7, 1 + i % 3)
			end
		end
	end
	-- śnieg po golu i lodowy pył spod sunącej piłki
	if gol and t < 15.2 then
		for i = 1, 20 do
			local a, b, c = los(i, 111), los(i, 112), los(i, 113)
			local x = d2 / mix(1.5, 2.3, a) + b
			local q = x % 1
			local p = BRAMA * V3((los(i, 114 + x // 1) - 0.5) * 21 + 0.5 * sin(t * 2 + i), 12 * (1 - q) + 0.15, mix(-2, 9, c))
			roj:grupa(p)
			roj:kostka(p, mix(0.20, 0.34, c) * gladko(0.1, 0.5, d2) * (1 - gladko(0.93, 1, q)) * (1 - gladko(14.2, 15.1, t)), 1 + i % 2)
		end
		if t > NIES0 then
			for i = 1, 10 do
				local x = (t - NIES0) * 2.2 + i / 10
				local q = x % 1
				local t0 = t - q / 2.2
				if t0 > NIES0 and t0 < NIES1 then
					local p = M.pilka(t0)
					p = V3(p.X, 0.15 + 0.9 * q * (1 - q), p.Z) + R * ((los(i, 121) - 0.5) * 2.4 * q)
					roj:grupa(p)
					roj:kostka(p, 0.32 * (1 - q), 1 + i % 3)
				end
			end
		end
	end
	-- piłka marznie: jasny błękit i kilka krążących kostek zamiast poświaty
	local zimna = if t < U1 then gladko(1.95, 2.75, t) elseif GOL then mix(1, 0.4, gladko(11.9, 13.1, t)) * (1 - gladko(WRACA, 15.5, t)) else 1 - gladko(PCHA, PCHA + 0.3, t)
	Mix.barwa(self.sc.pilka.m, Color3.new(1, 1, 1):Lerp(RGB(196, 236, 255), zimna))
	if t < U1 + 0.3 then Mix.aura(roj, 6, r.p, 1.7, 1.6 * t, 0.26, 1, zimna * (1 - gladko(U1, U1 + 0.3, t))) end
	roj:skoncz()
	self.lampaZ.CFrame = L.W(CF(r.p + V3(0, 1.0, 1.4)))
	local bs = 0
	for _, z in { { GWIAZDA, 1.0 }, { U1, 1.8 }, { KON, 1.4 }, { if GOL then TE else 99, 1.6 } } do
		local e = t - z[1]
		if e > -0.03 and e < 1 then bs = max(bs, z[2] * min(1, (e + 0.03) * 24) * exp(-6 * max(0, e))) end
	end
	self.lampa.Brightness = 0.9 * zimna + bs
end

function M:sila(t)
	local s = 0.30 * gladko(TUP, 2.75, t) * (1 - gladko(U1, U1 + 0.2, t)) + 0.35 * gladko(U1, U1 + 0.1, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { GWIAZDA, 0.6, 5 }, { U1, 0.9, 7 }, { KON, 1, 5 }, { PCHA, 0.6, 5 }, { if GOL then TE else 99, 1, 3 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * krawedz(e, z[3])) end
	end
	return s
end
return M
