--!native
--!optimize 2
-- OBRONA „NEON RONIN”: bramkarz powoli dobywa świecącej klingi, za bramką włącza się ogromny hologram samuraja-kota i powtarza jego ruchy.
-- Wszystko zastyga, pada jedno cięcie i w powietrzu zostaje cienka różowa kreska. Gdy dotyka jej piłka, kreska otwiera się w neonową siatkę (pion przed bramką
-- i kratka na murawie), a wielki miecz trzyma ją od góry. Obrona: klik miecza w pochwie i siatka zwija się w klatkę z piłką, samuraj kłania się i gaśnie.
-- Gol: piłka rozrywa siatkę, a hologram rozsypuje się w piksele.
-- Umowa jest w KONTRAKT.md. Obrona nie wie, co leci: bierze tylko chwile z Czas.luau.
-- Z czego to jest: rzeźby modele/skille/ronin.py (DaneHologramu, DaneMieczy), a linie siatki, klatka, smuga cięcia i piksele to jeden rój.
-- Wszystko liczy się w układzie bramki (U.BRAMA) i rysuje sztywno na boisku (L.naBoisku), bo kratka na murawie sięga za miejsce, od którego droga strzału się rozciąga.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Moje = require(script.Parent.CzasRonina)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Styl = require(script.Parent.StylObrony)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Bramkarz = require(script.Parent.Bramkarz)
local DaneH, DaneM = require(script.Parent.DaneHologramu), require(script.Parent.DaneMieczy)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local Y, Z, ZERO, TAU = Vector3.yAxis, Vector3.zAxis, Vector3.zero, 2 * math.pi
local M = {}
M.__index = M
local GOL, KL, KON, PEK, WRACA = Czas.GOL, Czas.KL, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili piłka siłuje się z siatką
local RZUT = Czas.RZUT or 1e3
local HOLO, OCZY, CISZA, CIECIE, KLATKA, UKLON, GASNIE, LAPA, LADUJE = Moje.HOLO, Moje.OCZY, Moje.CISZA, Moje.CIECIE, Moje.KLATKA, Moje.UKLON, Moje.GASNIE, Moje.LAPA, Moje.LADUJE
local RP, B0, BRAMA, PK = U.RP, U.B0, U.BRAMA, U.PK
local P0 = Styl.PK -- środek piłki w układzie bramki
local pchniecie = Bramkarz.pchniecie
local function dodaj(tab, nowe) for _, w in nowe do table.insert(tab, w) end end
local function blysk(d, szybko) return if d < -0.05 then 0 elseif d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end

---------------------------------------------------------------- siatka: pionowe i poziome linie przed bramką, piłka siedzi w ich zagłębieniu
local OKO, KOL, WIE = 1.45, 5, 2 -- bok oczka, ile kolumn i wierszy w każdą stronę od piłki
local DOL, GORA = 0.10 - P0.Y, 6.95 - P0.Y -- od murawy do wielkiego miecza
local BOK = OKO * KOL -- pół szerokości siatki
local PRZOD = 16.2 -- dokąd sięga kratka na murawie
local PION, POZIOM = { DOL, -2.2, -1.15, 0, 1.15, 2.2, GORA }, { -BOK, -2.7, -1.25, 0, 1.25, 2.7, BOK } -- gdzie załamują się linie przy piłce
local function napor(t) -- o ile brzegi siatki wychodzą przed piłkę: im mocniej piłka pcha, tym dalej
	local w = 0.30 + 0.55 * pchniecie(t)
	if GOL then w += 1.25 * gladko(PEK - 0.05, PCHA - 0.02, t) ^ 1.5 end
	return w
end
local UDERZENIE = { { KON, 0 }, { KON + 0.07, 1.55 }, { KON + 0.20, 0.82 }, { KON + 0.36, 1.06 }, { KON + 0.52, 1 } }
local function wSiatce(x, y, t, nap) -- (x, y) od piłki → punkt siatki w układzie bramki
	local r2 = x * x + y * y
	return P0 + V3(x, y, nap - (nap + RP + 0.10) * klucze(UDERZENIE, t, 2) * exp(-r2 / (2.5 + 1.6 * (nap - 0.3))))
end

---------------------------------------------------------------- co widzi strzał: dwa węzły siatki, które zaciskają się po bokach piłki, i kawał siatki za nią
local WEZEL = RP + 0.72
local function wezel(t, i) -- i = 1 lewy na ekranie, 2 prawy; w układzie bramki
	local st = if i == 1 then -1 else 1
	local x = gladko(KON - 0.02, KON + 0.15, t)
	local d = mix(BOK, WEZEL, x) - 0.35 * blysk(t - KON - 0.15, 9) * x
	local drz = if t > KON and t < PCHA then 0.02 + 0.05 * pchniecie(t) + (if GOL then 0.09 * gladko(PEK, PCHA, t) else 0) else 0
	return P0 + V3(st * d, drz * sin(t * 47 + 2 * i), 0.15 + drz * sin(t * 39 + i))
end
function M.lapy(t) -- +Y ku strzelcowi, +Z ku piłce
	local w = {}
	for i = 1, 2 do
		local p = BRAMA * wezel(min(max(t, KON + 0.4), PCHA), i)
		local ku = (PK - p).Unit
		local g = BRAMA.ZVector
		g = (g - ku * g:Dot(ku)).Unit
		w[i] = CFrame.fromMatrix(p + ku * 0.30, g:Cross(ku), g)
	end
	return w
end
function M.nadgarstki(t) -- węzły i kawałek linii za nimi: coś można na nie nawinąć
	local w = {}
	for i, l in M.lapy(t) do w[i] = { cf = CFrame.fromMatrix(l.Position - l.ZVector * 0.55, l.XVector, -l.ZVector), bok = 0.55, dl = 1.2 } end
	return w
end
M.BRYLA = V3(9.0, 6.6, 1.3) -- środek siatki
function M.tulow(_) return BRAMA * CF(P0.X, 3.7, P0.Z - 1.75) end

---------------------------------------------------------------- piłka po obronie: wisi w klatce, płynie nad łapę bramkarza, potem wyrzut do strzelca
local RUSZA = KLATKA + 0.12
local PRYSKA = RZUT - 0.18 -- klatka pęka u szczytu zamachu: dalej piłka leci już drogą rozciągniętą do gracza, a klatka zostałaby pusta
local rece -- gdzie bramkarz ma piłkę: przejęcie i wyrzut
local function chwyty(kto)
	rece = rece or { kto:pilka(LAPA), kto:pilka(RZUT) }
	return rece
end
function M.pilka(t, kto)
	local rk = chwyty(kto)
	if t < RUSZA then return PK + Y * (0.35 * gladko(PCHA + 0.05, RUSZA, t)) end
	if t < LAPA then
		local x = gladko(RUSZA, LAPA, t)
		return (PK + Y * 0.35):Lerp(rk[1], x) + Y * (4 * 1.3 * x * (1 - x))
	end
	if t <= RZUT then return kto:pilka(t) end
	local x = udzial(RZUT, WRACA, t)
	return rk[2]:Lerp(V3(B0.X, RP, B0.Z), x) + Y * (4 * 2.6 * x * (1 - x))
end
M.WSTRZASY = { { KL, 0.05 }, { HOLO, 0.10 }, { KON, 0.22 } }
dodaj(M.WSTRZASY, if GOL then { { 10.55, 0.05 }, { 10.74, 0.08 }, { PCHA, 0.40 }, { LADUJE, 0.10 } } else { { PCHA, 0.14 }, { KLATKA, 0.08 } })

---------------------------------------------------------------- hologram: ruch
-- czas; głowa: skłon, obrót, w górę; całość w górę; ręka: skłon (ujemny unosi miecz); miecz: kąt (0 leży nad bramką, 90 stoi), długość 0–1
local SAMURAJ = {
	{ HOLO, 0, 0, 0, 0, -10, 78, 0 }, { 3.92, 0, 0, 0, 0, -10, 78, 0 }, { 4.22, 4, 0, 0, 0, -15, 80, 1 }, { 4.66, 4, 0, 0, 0, -15, 80, 1 },
	{ CIECIE, 1, 4, 0.1, 0.1, -19, 90, 1 }, { CIECIE + 0.12, 9, -6, -0.2, -0.2, 2, -7, 1 }, { KON - 0.02, 9, -6, -0.2, -0.2, 2, -6, 1 }, { KON + 0.10, 3, 0, 0.2, 0.05, -2, 3, 1 }, { KON + 0.32, 6, 0, 0, 0, 0, 0, 1 },
	{ PEK, 6, 0, 0, 0, 0, 0, 1 },
}
dodaj(SAMURAJ, if GOL then {
	{ 10.56, 2, 0, 0.1, 0.1, -3, 3, 1 }, { 10.74, 6, 0, 0, 0, 0, 0, 1 }, { PCHA - 0.02, -6, 0, 0.3, 0.2, -7, 8, 1 }, { PCHA + 0.30, -16, 6, 0.6, 0.2, -30, 30, 1 },
} else {
	{ PCHA - 0.02, 6, 0, 0, 0, 0, 0, 1 }, { PCHA + 0.20, 8, 0, 0, 0, 2, 0, 0 }, { UKLON, 8, 0, 0, 0, 2, 0, 0 }, { 11.50, 30, 0, -0.9, -0.5, 10, 0, 0 }, { GASNIE, 30, 0, -0.9, -0.5, 10, 0, 0 },
})
-- włączanie i gaszenie jak w starym telewizorze: czas, szerokość, wysokość
local EKRAN = { { HOLO, 0.02, 0.02 }, { HOLO + 0.09, 1.10, 0.025 }, { HOLO + 0.13, 1.06, 0.05 }, { HOLO + 0.25, 0.97, 1.07 }, { HOLO + 0.36, 1.01, 0.98 }, { HOLO + 0.46, 1, 1 } }
if not GOL then dodaj(EKRAN, { { GASNIE, 1, 1 }, { GASNIE + 0.13, 1.08, 0.05 }, { GASNIE + 0.19, 1.05, 0.03 }, { GASNIE + 0.30, 0.02, 0.02 } }) end
local SRODEK = V3(0, 9.0, -4.2) -- do tej kreski się składa
local PIESC = V3(-29.5, 25, 18.8) * 0.28 -- środek pięści w układzie bramki

---------------------------------------------------------------- budowa
local TONY = { RGB(255, 255, 255), RGB(255, 176, 230), RGB(255, 74, 180), RGB(206, 36, 150), RGB(124, 48, 206), RGB(186, 250, 255), RGB(60, 232, 255), RGB(52, 134, 240), RGB(40, 66, 176), RGB(255, 190, 70) } -- 1–5 siatka od środka do brzegów, 6–9 hologram, 10 złoto
local ROZOWE, HOLOWE = { 1, 2, 3, 3, 2, 4 }, { 7, 8, 9, 8, 7, 3, 8, 6, 5, 9 }
local PIKSELI = 34 -- na tyle dużych pikseli rozsypuje się hologram
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, k = {}, lista = {} }, M)
	if not GOL then chwyty(sc.bramkarz) end
	local function bryla(dane, n, skala)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Size, m.Parent = "Ronin" .. n, 1, m.Size * (skala or 1), dom
		return { m = m, b = m.Size, wl = false }
	end
	local ma = {}
	for _, d in DaneH.siatki do ma[d.kosc] = d end
	for _, k in DaneH.kosci do
		local x = bryla(DaneH, k[1])
		x.nazwa, x.rodzic, x.staw = k[1], s.k[k[2]], V3(k[3], k[4], k[5])
		x.od = x.staw - (if x.rodzic then x.rodzic.staw else ZERO)
		s.k[k[1]] = x
		table.insert(s.lista, x)
	end
	s.wielki, s.wielkiCh = bryla(DaneM, "Wielki", DaneM.wielki), bryla(DaneM, "WielkiCh", DaneM.wielki)
	if GOL then -- skąd biorą się piksele: prawdziwe rogi kostek rzeźby
		s.pik = {}
		local skad = { "Glowa", "Tors", "Glowa", "Tors", "GlowaN", "Reka", "TorsN" }
		for i = 1, PIKSELI do
			local n = skad[i % #skad + 1]
			local v, st = ma[n].v, s.k[n].staw
			local q = (los(i, 5.5) * (#v / 3)) // 1 * 3 + 1
			s.pik[i] = st + V3(v[q], v[q + 1], v[q + 2]) / 1000
		end
	end
	s.roj = Mix.roj(dom, if GOL then 128 else 116, TONY, { obr = BRAMA.Rotation })
	s.gw = Mix.roj(dom, 4, { TONY[1], TONY[2], TONY[6] }, { wzor = "krzyz" })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 120, 210), false, 0, 18, s.lampaZ
	s.lampa = l
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, roz, cf) -- bryła z kostek (cf w układzie bramki), roz: mnożnik wielkości (Vector3) albo nil
	local jest = roz ~= nil and min(roz.X, roz.Y, roz.Z) > 0.004
	if k.wl ~= jest then
		k.wl, k.cf = jest, nil
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.roz ~= roz then
		k.roz = roz
		k.m.Size = k.b * roz
	end
	if k.cf ~= cf then
		k.cf = cf
		L.stan(k.m, BRAMA * cf)
	end
end
local JEDEN = V3(1, 1, 1)
local function jasnosc(k, x) -- świecąca bryła: 0 przygaszona, 1 pełna barwa
	x = math.round(math.clamp(x, 0, 1) * 40) / 40
	if k.jas ~= x then
		k.jas = x
		k.m.Color = RGB(150, 146, 172):Lerp(Color3.new(1, 1, 1), x)
	end
end
local function belka(roj, a, b, gr, ton, wys) -- prosta linia z jednej kostki, punkty w układzie bramki
	local d = b - a
	local dl = d.Magnitude
	if dl < 0.03 or gr < 0.02 then return end
	local s = BRAMA * ((a + b) / 2)
	roj:grupa(s, BRAMA.Rotation * CFrame.lookAlong(ZERO, d / dl, if abs(d.Y) > 0.9 * dl then Z else Y))
	roj:kostka(s, V3(gr, wys or gr, dl), ton)
end
function M:schowaj()
	self.roj:schowaj()
	self.gw:schowaj()
	for _, x in self.lista do poloz(x) end
	poloz(self.wielki)
	poloz(self.wielkiCh)
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- jedna chwila
function M:_samuraj(t)
	local d = t - PCHA
	local jest = t > HOLO and t < (if GOL then PCHA + 0.62 else GASNIE + 0.30)
	if not jest then
		for _, x in self.lista do poloz(x) end
		poloz(self.wielki)
		poloz(self.wielkiCh)
		return
	end
	local g, p = Tempo.gra(t), pchniecie(t)
	local zyje = gladko(HOLO + 0.4, HOLO + 0.7, t) * (1 - gladko(CISZA - 0.05, CISZA + 0.05, t) * (1 - gladko(KON + 0.2, KON + 0.6, t)))
	local function s(i) return klucze(SAMURAJ, t, i) end
	local drz = gladko(KON + 0.3, KON + 0.7, t) * (1 - gladko(PCHA - 0.05, PCHA, t)) * (0.35 + p + (if GOL then 1.3 * gladko(PEK, PCHA, t) else 0))
	local pozy = {
		Tors = CF(0, s(5) + 0.10 * zyje * sin(1.9 * g), 0),
		Glowa = CF(0, s(4) + 0.05 * zyje * sin(1.9 * g - 0.6), 0.5 * p) * KAT(0, rad(s(3) + 2.2 * zyje * sin(1.1 * g)), 0) * KAT(rad(s(2) + 7 * p), 0, 0),
		Reka = CF(0, 0, 0.75 * gladko(CIECIE, CIECIE + 0.12, t)) * KAT(rad(s(6) - 2.5 * p + 0.35 * drz * sin(t * 41)), 0, 0),
		Pas1 = CF(0.35 * zyje * sin(2.3 * g), 0, 0), Pas2 = CF(-0.6 * zyje * sin(1.9 * g + 1), 0, 0), Pas3 = CF(0.9 * zyje * sin(2.6 * g + 2), 0, 0),
	}
	local sx, sy = klucze(EKRAN, t, 2), klucze(EKRAN, t, 3)
	local S = if sx == 1 and sy == 1 then JEDEN else V3(sx, sy, min(1, 0.3 + sy))
	local zamkniete = not GOL and t > UKLON + 0.05
	local mruga = gladko(OCZY, OCZY + 0.10, t)
	for i, x in self.lista do
		x.cfm = (if x.rodzic then x.rodzic.cfm else CFrame.identity) * CF(x.od)
		if pozy[x.nazwa] then x.cfm *= pozy[x.nazwa] end
		local roz, cf = S, x.cfm
		if x.nazwa == "Oczy" then
			roz = if zamkniete then nil else S * V3(1, mruga * (1 + 0.12 * blysk(t - OCZY - 0.1, 8)), 1)
		elseif x.nazwa == "OczyZ" then
			roz = if zamkniete then S else nil
		end
		if roz and S ~= JEDEN then cf = CF(SRODEK + (cf.Position - SRODEK) * S) * cf.Rotation end
		if GOL and d > 0 and roz then -- gaśnie kawałkami, od góry; w tej samej chwili sypią się piksele
			local od = 0.03 + 0.05 * (i % 4) + (if x.nazwa:find("^Glowa") or x.nazwa:find("^Oczy") then 0 else 0.12)
			local q = gladko(od, od + 0.24, d)
			roz *= V3(1 + 0.10 * q, max(0, 1 - q), 1 - 0.5 * q)
			cf = CF(V3(((i * 7) % 5 - 2) * 0.45 * q, 0.5 * q, 0)) * cf
		end
		poloz(x, roz, cf)
	end
	local swiec = 0.72 + 0.10 * sin(2.4 * g) * zyje + 0.5 * blysk(t - HOLO - 0.2, 4) + 0.4 * blysk(t - KON, 3) + 0.3 * p
	for _, n in { "GlowaN", "TorsN", "RekaN", "Pas3" } do jasnosc(self.k[n], swiec) end
	-- wielki miecz wyrasta z pięści, tnie razem z bramkarzem, a potem leży nad bramką i trzyma siatkę
	local dl = max(0, s(8)) * (if GOL and d > 0 then 0 else 1)
	local r = self.k.Reka
	local cf = r.cfm * CF(PIESC - r.staw) * KAT(0, 0, rad(s(7) + 0.5 * zyje * sin(1.9 * g + 1) + 3.0 * p + 0.5 * drz * sin(t * 47)))
	self.mieczCF = cf
	poloz(self.wielki, if dl > 0.02 then V3(dl, S.Y, 1) else nil, cf)
	jasnosc(self.wielki, 0.80 + 0.2 * blysk(t - KON, 3) + 0.2 * p)
	poloz(self.wielkiCh, if t < 3.92 or (GOL and d > 0.25) then nil else S * (if GOL and d > 0 then 1 - gladko(0, 0.25, d) else sprezyscie(udzial(3.92, 4.10, t)) * (1 - (if GOL then 0 else gladko(PCHA + 0.14, PCHA + 0.24, t)))), cf)
end

function M:_siatka(t)
	local roj, e, d = self.roj, t - KON, t - PCHA
	if e < 0 then return end
	local g, nap = Tempo.gra(t), napor(t)
	local otw = wyjscie(udzial(0, 0.24, e), 3) -- kreska otwiera się w siatkę
	local zw = if GOL then 0 else gladko(0.0, KLATKA - PCHA, d) -- i zwija się do piłki
	local pil = if GOL then P0 else BRAMA:PointToObjectSpace(M.pilka(max(t, PCHA), self.sc.bramkarz))
	local peka = GOL and d > 0
	local pr = pchniecie(t)
	local napiecie = if GOL then gladko(PEK, PCHA, t) else 0
	local mocno = 0.5 * blysk(e, 5) + 0.35 * pr + 0.4 * napiecie
	local nr = 0
	local function linia(ax, ay, bx, by, gr) -- od piłki; po pęknięciu każdy kawałek odlatuje osobno
		nr += 1
		local a, b = wSiatce(ax, ay, min(t, PCHA), nap), wSiatce(bx, by, min(t, PCHA), nap)
		local r = sqrt((ax + bx) ^ 2 + (ay + by) ^ 2) / 2
		local ton = if r < 1.0 + 2.2 * mocno then 1 elseif r < 2.5 + 3 * mocno then 2 elseif r < 6.2 then 3 else 4
		if zw > 0 then a, b = a:Lerp(pil, zw), b:Lerp(pil, zw) end
		if peka then
			local krotki = nr % 3 == 0 -- co trzeci kawałek znika od razu: mniej kostek, gdy sypie się hologram
			if d > (if krotki then 0.20 else 0.80) then return end
			local x, y, z = los(nr, 3), los(nr, 7), los(nr, 9)
			local s, kier = (a + b) / 2, V3((ax + bx) / 2, (ay + by) / 2, 0)
			kier = (kier.Unit * (1 - 0.4 * z) + V3(0, 0.25, 0.9 * (x - 0.35)))
			local h = (1 - exp(-3 * d)) / 3
			s += kier * ((15 + 9 * y) * h / (1 + 0.16 * r)) - Y * (4.5 * d * d)
			local ob = KAT((x - 0.5) * 9 * d, (y - 0.5) * 6 * d, (z - 0.5) * 11 * d)
			local w = (1 - gladko(0.22 + 0.22 * x, 0.50 + 0.30 * x, d)) * (if krotki then 1 - gladko(0.05, 0.20, d) else 1) * 0.5
			local v = ob * ((b - a) * w * min(1, 2.4 / max(0.1, (b - a).Magnitude)))
			if s.Y - abs(v.Y) < 0.1 then s = V3(s.X, 0.1 + abs(v.Y), s.Z) end
			belka(roj, s - v, s + v, gr * 1.35, ton)
			return
		end
		belka(roj, a, b, gr * (1 - 0.35 * zw), ton)
	end
	if zw < 0.97 then
		for i = -KOL, KOL do
			local x, gr = i * OKO, 0.15 + (if abs(i) < 2 then 0.05 else 0) + 0.07 * mocno
			local ile = wyjscie(udzial(0.012 * abs(i), 0.17 + 0.012 * abs(i), e), 3)
			if abs(i) < 2 then
				for j = 1, 6 do linia(x, PION[j] * ile, x, PION[j + 1] * ile, gr) end
			else
				linia(x, DOL * ile, x, GORA * ile, gr)
			end
		end
		for i = -WIE, WIE do
			local y, gr = i * OKO * otw, 0.15 + (if abs(i) < 2 then 0.05 else 0) + 0.07 * mocno
			if abs(i) < 2 then
				for j = 1, 6 do linia(POZIOM[j], y, POZIOM[j + 1], y, gr) end
			else
				linia(-BOK, y, BOK, y, gr)
			end
		end
	end
	-- kratka na murawie: te same kolumny biegną dalej ku strzelcowi
	local zn = if GOL then gladko(0.05, 0.75, d) else gladko(0, 0.30, d)
	if zn < 1 then
		local z0 = P0.Z + 0.3
		for i = -KOL, KOL do
			local x = P0.X + i * OKO
			local kon = mix(z0, PRZOD - 0.35 * abs(i), wyjscie(udzial(0.10 + 0.012 * abs(i), 0.48, e), 3))
			local pocz = if GOL then mix(z0, kon, zn) else z0
			if not GOL then kon = mix(kon, z0, zn) end
			belka(roj, V3(x, 0.07, pocz), V3(x, 0.07, kon), 0.17, if abs(i) < 2 then 2 elseif abs(i) < 4 then 3 else 4, 0.06)
		end
		for j = 1, 4 do
			local z = z0 + j * 2.45
			local w = BOK * wyjscie(udzial(0.12 + 0.07 * j, 0.36 + 0.07 * j, e), 3) * (1 - (if GOL then gladko(0.03 + 0.1 * j, 0.3 + 0.1 * j, d) else gladko(0.20 - 0.05 * j, 0.36 - 0.05 * j, d)))
			belka(roj, V3(P0.X - w, 0.075, z), V3(P0.X + w, 0.075, z), 0.17, if j < 2 then 2 elseif j < 4 then 3 else 4, 0.06)
		end
	end
	-- węzły: dwa romby zaciskają się na piłce
	local w = gladko(-0.02, 0.05, e) * (1 - (if GOL then gladko(0, 0.12, d) else gladko(0.02, 0.22, d)))
	if w > 0.03 then
		for i = 1, 2 do
			local q = wezel(min(t, PCHA), i)
			roj:grupa(BRAMA * q, BRAMA.Rotation * KAT(0, 0, pi / 4))
			roj:kostka(BRAMA * q, V3(0.74, 0.74, 0.42) * (w * (1 + 0.15 * pr)), 7)
			roj:kostka(BRAMA * (q + V3(0, 0, 0.10)), V3(0.40, 0.40, 0.42) * (w * (1 + 0.15 * pr)), 1)
		end
	end
	-- impulsy: jasne kostki biegną po liniach do piłki
	local imp = gladko(0.5, 0.9, e) * (1 - gladko(-0.12, -0.02, d))
	if imp > 0.03 then
		for i = 1, 8 do
			local x = (g * (0.75 + 0.2 * los(i, 2)) + i * 0.377) % 1
			local st, rz = if i % 2 == 0 then 1 else -1, (i // 2 % 3 - 1) * OKO
			local od = (1 - x) ^ 1.3
			local q = if i % 4 < 2 then wSiatce(st * BOK * od, rz, t, nap) else wSiatce(rz, (if st > 0 then GORA else DOL) * od, t, nap)
			roj:grupa(BRAMA * q)
			roj:kostka(BRAMA * (q + V3(0, 0, 0.05)), 0.36 * imp * gladko(0, 0.12, x) * (1 - gladko(0.86, 1, x)), 1)
		end
	end
end

-- (obrona) klatka z siatki: sześcian z linii kręci się powoli wokół piłki, aż do wyrzutu
function M:_klatka(t)
	if GOL then return end
	local s = sprezyscie(udzial(KLATKA - 0.10, KLATKA + 0.20, t)) * (1 - gladko(PRYSKA - 0.03, PRYSKA + 0.05, t))
	if s < 0.03 then return end
	local g = Tempo.gra(t)
	local p = BRAMA:PointToObjectSpace(M.pilka(t, self.sc.bramkarz))
	local c = CF(p) * KAT(0, 0.5 + 1.5 * g, 0) * KAT(0.42, 0, 0.30)
	local a = 1.28 * s
	for i = 1, 3 do
		for u = -1, 1 do
			for v = -1, 1 do
				local rog = u ~= 0 and v ~= 0
				if u ~= 0 or v ~= 0 then
					local q = if i == 1 then { V3(-a, u * a, v * a), V3(a, u * a, v * a) } elseif i == 2 then { V3(u * a, -a, v * a), V3(u * a, a, v * a) } else { V3(u * a, v * a, -a), V3(u * a, v * a, a) }
					belka(self.roj, c * q[1], c * q[2], (if rog then 0.17 else 0.09) * s, if rog then 3 else 2)
				end
			end
		end
	end
end

local SMUGA = 20 -- z ilu kawałków jest półksiężyc cięcia
function M:_roj(t)
	local roj, g, d = self.roj, Tempo.gra(t), t - PCHA
	local kam = L.gdzieKamera()
	-- 1. pierwszy błysk klingi: kilka różowych pikseli spod łapy
	local br = self.sc.bramkarz
	local mi = br.miecz and br.miecz.Position or U.STOI.Position
	Mix.wybuch(roj, 8, mi, t - KL, { zas = 1.3, zyc = 0.5, bok = 0.20, spad = 2, ton = ROZOWE, ziarno = 3 })
	Mix.wybuch(roj, 10, mi, t - Moje.BLYSNIE - 0.04, { zas = 2.0, zyc = 0.5, bok = 0.26, spad = 2, ton = ROZOWE, ziarno = 9 })
	if t > KL + 0.2 and t < Moje.BLYSNIE then -- klinga sypie iskrami, gdy powoli wychodzi z pochwy
		for i = 1, 6 do
			local x = (1.5 * t + i / 6) % 1
			roj:grupa(mi)
			roj:kostka(mi + BRAMA:VectorToWorldSpace(V3(0.5 * sin(i * 2.4) * (0.4 + x), 0.15 + 1.1 * x, 0.4 * cos(i * 2.4))), 0.19 * sin(pi * x) * gladko(KL + 0.2, KL + 0.4, t), ROZOWE[i])
		end
	end
	-- 2. hologram: jasna kreska przy włączaniu i gaszeniu, potem piksele odrywają się od brzegów i płyną w górę
	local function kreska(od, w, gr)
		if w > 0.03 and gr > 0.03 then belka(roj, SRODEK + V3(-11 * w, 0, 3), SRODEK + V3(11 * w, 0, 3), gr, 6) end
	end
	if t > HOLO - 0.03 and t < HOLO + 0.26 then kreska(HOLO, wyjscie(udzial(HOLO - 0.03, HOLO + 0.08, t), 2), 0.42 * (1 - gladko(HOLO + 0.12, HOLO + 0.25, t))) end
	if not GOL and t > GASNIE + 0.08 and t < GASNIE + 0.36 then kreska(GASNIE, 1 - gladko(GASNIE + 0.15, GASNIE + 0.32, t), 0.42 * gladko(GASNIE + 0.08, GASNIE + 0.14, t)) end
	local pyl = gladko(HOLO + 0.3, HOLO + 0.6, t) * (1 - gladko(CISZA - 0.08, CISZA + 0.06, t) * (1 - gladko(KON + 0.3, KON + 0.7, t))) * (1 - gladko(if GOL then PCHA - 0.05 else UKLON, if GOL then PCHA else GASNIE, t))
	if pyl > 0.03 then
		for i = 1, 10 do
			local x = (g * (0.34 + 0.14 * los(i, 1)) + los(i, 2)) % 1
			local st = if i % 2 == 0 then 1 else -1
			local q = V3(st * (5.2 + 4.8 * los(i, 3)) + 0.5 * sin(3 * x + i), 4.5 + 11 * x, -2.2 - 1.5 * los(i, 4))
			roj:grupa(BRAMA * q)
			roj:kostka(BRAMA * q, (0.22 + 0.26 * los(i, 5)) * pyl * gladko(0, 0.12, x) * (1 - gladko(0.7, 1, x)), if i % 4 == 0 then 3 elseif i % 2 == 0 then 6 else 7)
		end
	end
	-- 3. CIĘCIE: półksiężyc za wielkim mieczem, kreski za susem bramkarza; potem zostaje tylko cienka linia na wysokości piłki
	local c = t - CIECIE
	if c > 0 and c < 0.30 then
		local gl, og = klucze(SAMURAJ, t, 7), klucze(SAMURAJ, max(CIECIE, t - 0.085), 7)
		og = mix(og, gl, gladko(0.12, 0.20, c))
		if og - gl > 2 then
			local cf = self.mieczCF or CF(PIESC)
			local C = V3(PIESC.X, cf.Position.Y, PIESC.Z + 0.12)
			for i = 1, SMUGA do
				local x, x1 = (i - 1) / SMUGA, i / SMUGA
				local a, b = rad(mix(gl, og, x)), rad(mix(gl, og, x1))
				local w = 3.4 * (1 - x) ^ 1.3 * min(1, 6 * x1)
				local R = 15.6 - w / 2
				local p, q = C + V3(cos(a), sin(a), 0) * R, C + V3(cos(b), sin(b), 0) * R
				roj:grupa(BRAMA * p, BRAMA.Rotation * KAT(0, 0, (a + b) / 2))
				roj:kostka(BRAMA * ((p + q) / 2), V3(w, (q - p).Magnitude + 0.12, 0.22), if x < 0.2 then 1 elseif x < 0.5 then 2 elseif x < 0.8 then 3 else 4)
			end
		end
	end
	if c > 0.03 and c < 0.42 then
		local a, b = V3(0.1, 0, 3.6), V3(5.9, 0, 9.3)
		local x, y = gladko(0.03, 0.12, c), gladko(0.10, 0.26, c)
		for i, h in { 0.8, 1.7, 2.6, 3.4 } do
			belka(roj, a:Lerp(b, min(x, y * (1 + 0.06 * i))) + V3(0, h, 0.1 * i), a:Lerp(b, x) + V3(0, h, 0.1 * i), 0.17 * (1 - 0.7 * y), if i % 2 == 0 then 2 else 3)
		end
	end
	if c > 0.04 and t < KON then -- cisza: sama kreska
		local x = wyjscie(udzial(0.04, 0.13, c), 2)
		belka(roj, V3(P0.X - BOK, P0.Y, P0.Z + 0.3), V3(P0.X - BOK + 2 * BOK * x, P0.Y, P0.Z + 0.3), 0.17, 1)
	end
	self:_siatka(t)
	-- 4. uderzenie i zrywy: iskry spod węzłów
	local e = t - KON
	if e > 0 and e < 0.42 then
		local ku = (kam - PK).Unit
		Mix.pierscien(roj, 14, CFrame.lookAlong(PK + ku * 1.0, ku) * KAT(pi / 2, 0, 0), 1.4 + 4.4 * wyjscie(e / 0.42, 3), 0.50 * (1 - gladko(0.35, 1, e / 0.42)), function(_, i) return ({ 1, 3 })[i % 2 + 1] end, { kat = 6 })
	end
	Mix.wybuch(roj, 14, PK, e, { zas = 4.4, zyc = 0.6, bok = 0.36, spad = 3, kier = BRAMA.ZVector * 1.4, ton = ROZOWE, ziarno = 21 })
	for i = 1, 3 do
		local s = ({ 0.55, 1.52, 2.45 })[i]
		Mix.wybuch(roj, 8, PK, t - Czas.BOJ - s, { zas = 3.0, zyc = 1.0, bok = 0.32, spad = 1, ton = ROZOWE, ziarno = 30 + i })
	end
	if GOL then
		-- 5a. samuraj rozsypuje się w piksele: od głowy w dół, każdy piksel chwilę wisi, potem spada
		if d > 0 and d < 1.7 then
			for i, q in self.pik do
				local a, b, f = los(i, 41), los(i, 42), los(i, 43)
				local x = d - 0.02 - 0.24 * math.clamp(1 - q.Y / 14, 0, 1)
				local zyc = 0.95 + 0.5 * a
				if x > 0 and x < zyc then
					local w = (0.62 + 0.62 * b) * min(1, 0.4 + x * 9) * (1 - gladko(0.50, 1, x / zyc))
					local v = V3((q.X * 0.55 + 5 * (f - 0.5)), 3.4 * b, 3.2 * a)
					local s = q + v * ((1 - exp(-2.2 * x)) / 2.2) - Y * (5.5 * x * x)
					if s.Y < w / 2 then s = V3(s.X, w / 2, s.Z) end
					roj:grupa(BRAMA * s)
					roj:kostka(BRAMA * s, w, HOLOWE[i % 10 + 1])
				end
			end
			-- wielki miecz pęka na kawałki
			for i = 1, 8 do
				local x = PIESC.X + 1.8 + 1.85 * i
				local a, b = los(i, 51), los(i, 52)
				local s = V3(x + 2.5 * (a - 0.5) * d * 3, PIESC.Y + 0.4 + (3 + 5 * b) * d - 7 * d * d, PIESC.Z + 5 * a * d)
				if s.Y < 0.2 then s = V3(s.X, 0.2, s.Z) end
				local w = 1 - gladko(0.35 + 0.2 * a, 0.8 + 0.2 * a, d)
				local v = V3(cos(rad(4) + (a - 0.5) * 9 * d), sin(rad(4) + (a - 0.5) * 9 * d), 0) * (0.86 * w)
				belka(roj, s - v, s + v, 0.42 * w, if i % 3 == 0 then 1 elseif i % 3 == 1 then 2 else 3, 0.95 * w)
			end
		end
		-- 5b. klinga bramkarza pęka, pac na pupę, iskra z rękojeści
		Mix.wybuch(roj, 9, mi, d, { zas = 2.6, zyc = 0.6, bok = 0.30, spad = 4, ton = ROZOWE, ziarno = 61 })
		if t > LADUJE then
			Mix.wybuch(roj, 9, U.STOI * V3(6.0, 0.3, 9.6), t - LADUJE, { zas = 2.4, zyc = 0.6, bok = 0.34, spad = 3, ton = { 8, 7, 5 }, ziarno = 63 })
			for i, s in { 12.36, 12.78 } do Mix.wybuch(roj, 5, mi + Y * 0.6, t - s, { zas = 1.1, zyc = 0.45, bok = 0.17, spad = 4, ton = ROZOWE, ziarno = 65 + i }) end
		end
	else
		-- 6. KLIK: fala wraca do piłki, a klatka zatrzaskuje się; przy wyrzucie rozpada się na piksele
		self:_klatka(t)
		Mix.wybuch(roj, 10, M.pilka(KLATKA, br), t - KLATKA, { zas = 2.8, zyc = 0.6, bok = 0.28, spad = 1, ton = ROZOWE, ziarno = 71 })
		Mix.wybuch(roj, 6, mi, t - PCHA, { zas = 1.2, zyc = 0.45, bok = 0.20, spad = 2, ton = ROZOWE, ziarno = 73 })
		Mix.wybuch(roj, 14, M.pilka(PRYSKA, br), t - PRYSKA, { zas = 2.6, zyc = 0.6, bok = 0.26, spad = 3, ton = ROZOWE, ziarno = 75 })
	end
end
function M:_gwiazdki(t)
	local gw = self.gw
	local function blysnij(p, od, dl, w, ton) -- krzyżyk z pikseli: rośnie i gaśnie
		local x = (t - od) / dl
		if x <= 0 or x >= 1 then return end
		local ku = (L.gdzieKamera() - p).Unit
		gw:grupa(p, CFrame.lookAlong(ZERO, -ku) * KAT(0, 0, 0.5 * x))
		gw:kostka(p + ku * 0.8, w * sin(pi * x ^ 0.6), ton)
	end
	local mi, dl = self.sc.bramkarz.miecz, self.sc.bramkarz.klinga or 0
	if mi then
		blysnij(mi * V3(0, 0, -0.6), KL - 0.04, 0.34, 1.0, 2)
		blysnij(mi * V3(0, 0, -0.45 - dl), Moje.BLYSNIE + 0.08, 0.36, 1.5, 1) -- iskra na czubku klingi
		if not GOL then blysnij(mi.Position, PCHA - 0.03, 0.34, 1.3, 1) end
	end
	if not GOL then blysnij(BRAMA * (SRODEK + Z * 3), GASNIE + 0.26, 0.36, 2.2, 3) end
end

function M:_rysuj(t)
	self:_samuraj(t)
	self.roj:zacznij()
	self:_roj(t)
	self.roj:skoncz()
	self.gw:zacznij()
	self:_gwiazdki(t)
	self.gw:skoncz()
	local koniec = if GOL then gladko(PCHA + 0.1, PCHA + 0.8, t) else gladko(PCHA + 0.2, GASNIE + 0.2, t)
	local mi = self.sc.bramkarz.miecz
	self.lampaZ.CFrame = CF(if t < CIECIE and mi then mi.Position + Y * 0.6 + BRAMA.ZVector else BRAMA * V3(0, 4.4, 9.0))
	self.lampa.Brightness = (0.5 * gladko(KL, KL + 0.5, t) + 0.5 * gladko(KON, KON + 0.1, t)) * (1 - 0.6 * gladko(CISZA, CISZA + 0.2, t) * (1 - gladko(KON, KON + 0.05, t))) * (1 - koniec) + 0.9 * blysk(t - KON, 5) + 1.1 * blysk(t - PCHA, 5)
end
function M:ustaw(t)
	L.naBoisku(function() self:_rysuj(t) end)
end

function M:sila(t) -- 0–1: jak mocno świeci ta chwila; w ciszy zero, dopiero potem błysk
	return max(0.30 * blysk(t - Moje.BLYSNIE - 0.08, 6), 0.40 * blysk(t - HOLO - 0.1, 6), 0.55 * blysk(t - KON, 5), (if GOL then 0.8 else 0.4) * blysk(t - PCHA, 6))
end
return M
