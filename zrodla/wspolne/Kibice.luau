--!optimize 2
-- KIBICE: jak koty z trybun dopingują gracza. Same liczby i czyste funkcje: części trzyma i przesuwa Boisko.luau (B:ustaw), a stawia je Strefy/Czesci.luau.
-- Doping prowadzi klient, jeden na całą grę, dla pasa, na którym jest gracz:
--   local d = Kibice.nowy()
--   d:krok(dt, t, wzrok, sila)      -- co klatkę, potem boisko:ustaw(t, d). wzrok: na co patrzą (układ pasa); sila: 0–1, gdy gracz biegnie z piłką (Kibice.sila), nil: czekają na niego
--   d:impuls(moc)                   -- trafiony klocek albo próg szczęścia: krótki wspólny podskok
--   d:cisza(ile)                    -- zamach: przykucają i zamierają na tyle sekund
--   d:gol(klasa)                    -- klasa skilla 1–6: wybuch radości i konfetti;  d:jek(): obrona albo strata piłki; d:zacheta(): sam podskok po niej
--   d:odNowa(t)                     -- gracz wszedł na inny pas
-- DLA DŹWIĘKU: d.doping (0–1, jak głośno) i d.naChwile = function(co, moc): "impuls", "cisza", "gol", "jek" (moc 0–1). Drugi „gol” (moc do 0.5) to powtórka po scenie kapsuły.
-- Pasy bez gracza ruszają się prosto: Kibice.prosty(t, radosc) → stan do tych samych funkcji (boisko:ustaw(t, liczba)).
-- Funkcje pozy nic nie zapamiętują i nie tworzą tabel: Kibice.poza(k, d), uniesienie(k, d), rekwizyt(k, u, t), tablica(b, u, t), konfetti(i, d). Kibice.kibic(k) dopisuje kotu jego rytm.
local TR = require(script.Parent.BoiskoDane).TRYBUNA
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, pi, abs, sqrt, exp, min, max, clamp, floor = math.sin, math.pi, math.abs, math.sqrt, math.exp, math.min, math.max, math.clamp, math.floor
local K = {}
K.__index = K

---------------------------------------------------------------- liczby (study, sekundy, radiany)
local L = {
	SPOKOJ = { wys = 0.16, tempo = 2.2, buja = 0.05, patrzy = 0.35 }, -- nikt nie biegnie: wysokość podskoku, tempo, kołysanie na boki, jak mocno patrzą na gracza
	GEST = { co = 34, trwa = 1.2, skok = 0.95, macha = 0.2 }, -- w spokoju każdy co tyle sekund podskoczy albo pomacha (44 koty, więc ktoś co 0,8 s)
	BIEG = { wys = 0.95, tempo = 4.0, buja = 0.08 }, -- tyle dochodzi przy pełnym dopingu
	SILA = { start = 0.30, szczescie = 0.45, klocki = 0.25, stoi = 0.65 }, -- z czego bierze się doping; stoi: gdy gracz z piłką stoi
	WZROK = { kat = math.rad(35), goni = 6 }, -- największy obrót kota
	FALA = { v = 46, szer = 8, wys = 1.1, co = 2.6, od = 4 }, -- od gracza do bramki; od: gdy jest już przy bramce, fala rusza stąd
	IMPULS = { trwa = 0.42, wys = 0.95 },
	CISZA = { trwa = 0.5, pochyl = 0.20 },
	JEK = { trwa = 0.8, pochyl = 0.34, kreci = 0.15, zacheta = 1.3, sila = 0.5 }, -- po jęku jeden podskok i przez zacheta sekund doping o tej sile
	GOL = { tempo = 5.6, buja = 0.03, pochyl = -0.07, -- klasa skilla → ile trwa, jak wysoko, ile konfetti, ile wystrzałów
		{ trwa = 3.0, wys = 1.45, ile = 16, razy = 1 }, { trwa = 3.2, wys = 1.55, ile = 18, razy = 1 }, { trwa = 3.5, wys = 1.65, ile = 20, razy = 1 },
		{ trwa = 4.2, wys = 1.85, ile = 24, razy = 2 }, { trwa = 4.8, wys = 1.95, ile = 28, razy = 2 }, { trwa = 5.6, wys = 2.1, ile = 28, razy = 3 },
	},
	REKWIZYT = { tempo = 2.2, prog = 0.38, macha = 0.30 }, -- szaliki i flagi: jak szybko idą w górę; od jakiego dopingu podnoszą je najbardziej ociągający się
	TABLICA = { od = 0.45, do_ = 0.2, tempo = 0.95 }, -- tabliczki wyjeżdżają od tego dopingu, chowają się poniżej do_
	KONFETTI = { ile = 28, bok = V3(0.95, 0.4, 0.95), trwa = 2.7, co = 1.25 }, -- jedna pula na całą grę; co: odstęp wystrzałów
}
K.L = L
local S, G, B, W, F, I, J, R = L.SPOKOJ, L.GEST, L.BIEG, L.WZROK, L.FALA, L.IMPULS, L.JEK, L.REKWIZYT
local OKNO = G.trwa / G.co

---------------------------------------------------------------- doping
local ZERO = Vector3.zero
function K.nowy()
	return setmetatable({
		t = 0, faza = 0, doping = 0, wys = S.wys, buja = S.buja, pochyl = 0, kreci = 0, luz = 1, spok = 1, -- to czytają funkcje pozy
		wx = 0, wz = 0, patrzy = S.patrzy, falaZ = 999, falaSila = 0, impH = 0, rek = 0, tab = 0,
		falaT = 0, falaOd = 0, impT = 99, impMoc = 0, ciszaZ = 0, ciszaS = 0, golT = 99, golS = 0, klasa = L.GOL[1], jekT = 99, jekS = 0, tabTak = false,
	}, K)
end
function K:odNowa(t)
	local f = self.naChwile
	table.clear(self)
	for k, v in K.nowy() do self[k] = v end
	self.t, self.faza, self.naChwile = t, S.tempo * t, f -- ta sama chwila kołysania co na pasie bez gracza
end
local function chwila(d, co, moc) if d.naChwile then d.naChwile(co, moc) end end
function K:impuls(moc)
	moc = moc or 1
	if self.impT >= I.trwa then self.impT, self.impMoc = 0, moc end -- dwa naraz: drugi nie szarpie, tylko brzmi
	chwila(self, "impuls", moc)
end
function K:cisza(ile)
	if self.ciszaZ <= 0 then chwila(self, "cisza", 1) end
	self.ciszaZ = max(self.ciszaZ, ile or L.CISZA.trwa)
end
function K:gol(klasa, znow) -- znow: ta sama radość jeszcze raz, gdy kamera wraca do kotka (w scenie strzału trybun prawie nie widać)
	klasa = clamp(klasa or 1, 1, #L.GOL)
	self.klasa, self.golT, self.jekT, self.ciszaZ = L.GOL[klasa], 0, 99, 0
	chwila(self, "gol", (0.5 + 0.5 * klasa / #L.GOL) * (if znow then 0.5 else 1))
end
function K:jek()
	self.jekT, self.golT, self.ciszaZ = 0, 99, 0
	chwila(self, "jek", 1)
end
function K:zacheta() self.jekT, self.golT = J.trwa + 0.1, 99 end -- sam wspólny podskok na pocieszenie, bez jęku
function K.sila(szczescie, klocek, ile, bieg) -- doping gracza z piłką: ile szczęścia nabił (0–1), który klocek trafił z ilu, jak szybko biegnie (0–1)
	local q = L.SILA
	return (q.start + q.szczescie * szczescie + q.klocki * klocek / max(1, ile)) * (q.stoi + (1 - q.stoi) * bieg)
end
local function dojdz(x, cel, w) return x + (cel - x) * (1 - exp(-w)) end -- w: szybkość × czas klatki
function K:krok(dt, t, wzrok, sila)
	local d = self
	if t - d.t > 1 then d:odNowa(t) end -- gracza tu nie było: stary gol już przebrzmiał
	d.t = t
	d.golT, d.impT, d.ciszaZ = d.golT + dt, d.impT + dt, max(0, d.ciszaZ - dt)
	local bylo = d.jekT
	d.jekT += dt
	if bylo < J.trwa + 0.2 and d.jekT >= J.trwa + 0.2 then d:impuls(0.9) end -- „nic się nie stało, jeszcze raz!”
	local gol, jek, cisza = d.golT < d.klasa.trwa, d.jekT < J.trwa, d.ciszaZ > 0
	d.ciszaS = dojdz(d.ciszaS, if cisza then 1 else 0, dt * (if cisza then 13 else 7))
	d.jekS = dojdz(d.jekS, if jek then 1 else 0, dt * (if jek then 9 else 5))
	d.golS = dojdz(d.golS, if gol then 1 else 0, dt * (if gol then 9 else 2.4))
	local cel = if gol then 1 elseif jek or cisza then 0 else max(sila or 0, if d.jekT < J.trwa + J.zacheta then J.sila else 0)
	d.doping = dojdz(d.doping, cel, dt * (if cisza or jek then 10 elseif gol then 8 elseif cel > d.doping then 2.6 else 1.8))
	local x, spok = d.doping, (1 - d.ciszaS) * (1 - d.jekS)
	local nadBieg = d.golS * (d.klasa.wys - S.wys - B.wys)
	d.spok, d.luz = spok, max(0, 1 - 2.5 * x) * spok
	d.wys = (S.wys + B.wys * x + nadBieg) * spok
	d.faza += dt * (S.tempo + B.tempo * x + (L.GOL.tempo - B.tempo) * d.golS) * (0.15 + 0.85 * spok)
	d.buja = (S.buja + B.buja * x + L.GOL.buja * d.golS) * spok
	d.pochyl = L.CISZA.pochyl * d.ciszaS + J.pochyl * d.jekS + L.GOL.pochyl * d.golS * spok
	if abs(d.pochyl) < 0.002 then d.pochyl = 0 end
	d.kreci = J.kreci * d.jekS
	-- wzrok goni za piłką, więc przy zmianie celu nikt nie szarpie głową
	wzrok = wzrok or ZERO
	d.wx, d.wz = dojdz(d.wx, wzrok.X, dt * W.goni), dojdz(d.wz, wzrok.Z, dt * W.goni)
	d.patrzy = dojdz(d.patrzy, if sila or gol or cisza or jek then 1 else S.patrzy, dt * 4)
	-- fala biegnie od gracza do bramki, przed nią i za nią zwykły doping
	d.falaT += dt
	if d.falaT > F.co then d.falaT, d.falaOd = 0, max(d.wz, F.od) + F.szer end
	d.falaZ = d.falaOd - F.v * d.falaT
	d.falaSila = F.wys * clamp((x - 0.2) * 1.6, 0, 1) * min(1, d.falaT * 4) * spok * (1 - d.golS)
	d.impH = if d.impT < I.trwa then I.wys * d.impMoc * sin(pi * d.impT / I.trwa) else 0
	local ku = if gol then 1 elseif jek then 0 elseif cisza then d.rek * 0.6 else x
	d.rek += clamp(ku - d.rek, -dt * R.tempo, dt * R.tempo)
	if x > L.TABLICA.od then d.tabTak = true elseif x < L.TABLICA.do_ and not cisza then d.tabTak = false end
	d.tab = clamp(d.tab + (if d.tabTak then dt else -dt) * L.TABLICA.tempo, 0, 1)
end
local proste = { prosto = true, golT = 99, klasa = L.GOL[1] }
function K.prosty(t, radosc) -- pas bez gracza; radosc 0–1, jak dawniej
	local d = proste
	d.t, d.faza, d.wys, d.buja, d.rek = t, t * (S.tempo + 4.5 * radosc), S.wys + 1.5 * radosc, S.buja * (1 + 2 * radosc), radosc
	d.tab = if radosc > L.TABLICA.od then 1 else 0
	return d
end

---------------------------------------------------------------- kot: Czesci daje k = { nr, rzad (1 dolny, 2 górny), x, z (układ pasa), l1, l2 (0–1, stałe dla niego), rek = nil | "szalik" | "flaga" }
function K.kibic(k) -- dopisuje jego rytm
	k.bok, k.f, k.w, k.g, k.macha = if k.x < 0 then -1 else 1, k.l1 * 6, 0.8 + 0.5 * k.l2, (k.nr * 0.618) % 1, k.nr % 3 == 0
	k.m = 0.72 + 0.07 * ((k.nr * 7) % 5) -- jak wysoko skacze
	k.p = if k.rzad == 1 then 1 else 0.6 -- w górnym rzędzie pochylają się mniej, żeby nie wejść w głowy przed sobą
	k.prog = R.prog * ((k.nr * 0.382) % 1) -- od jakiego dopingu podnosi szalik albo flagę
end
local BOK, PRZOD = 0.98, 1.27 -- połowa szerokości stóp i jak daleko przed środkiem są łapki: przechylony kot staje na ich brzegu, więc nie wchodzi w siedzenie
function K.poza(k, d) -- → wysokość nad siedzeniem, obrót w stronę gracza, pochylenie do przodu, przechył na bok
	local h = abs(sin(d.faza * k.w + k.f)) * d.wys * k.m
	local r = d.buja * sin(d.t * 1.7 * k.w + k.f)
	if d.prosto then return h + BOK * abs(r), 0, 0, r end
	if d.luz > 0 then
		local x = ((d.t / G.co + k.g) % 1) / OKNO
		if x < 1 then
			if k.macha then r += d.luz * G.macha * sin(4 * pi * x) * sin(pi * x) else h += d.luz * G.skok * sin(pi * x) ^ 2 end
		end
	end
	local x = (k.z - d.falaZ) / F.szer
	if x > -1 and x < 1 then
		local q = 1 - x * x
		h += d.falaSila * q * q
	end
	h += d.impH * k.m
	local dz, dx = d.wz - k.z, k.bok * (k.x - d.wx)
	local q = dz / sqrt(dz * dz + dx * dx) -- sinus kierunku, więc obrót sam miękko dochodzi do największego
	local a = W.kat * d.patrzy * q * (1.5 - 0.5 * q * q)
	local p = d.pochyl * k.p
	if d.kreci > 0.001 then a = clamp(a + d.kreci * sin(d.t * 8 + k.f * 0.2), -W.kat, W.kat) end
	return h + BOK * abs(r) + PRZOD * abs(p), k.bok * a, -p, r
end

---------------------------------------------------------------- szalik i flaga: jadą razem z kotem, u: 0 w dole, 1 w górze
local function gladko(x) return x * x * (3 - 2 * x) end
function K.uniesienie(k, d) return gladko(clamp((d.rek - k.prog) / (1 - R.prog), 0, 1)) end
function K.rekwizyt(k, u, t) -- → miejsce względem kota (przód w −Z, stopy w zerze)
	local m = u * R.macha * sin(t * 5.2 * k.w + k.f)
	if k.rek == "szalik" then -- spod brody, przed buzią, nad uszy
		return CF(0.5 * m, 0.88 + 3.95 * u, -1.02 - 0.85 * sin(pi * u) + 0.6 * u) * KAT(0, 0, 0.5 * m)
	end
	return CF(1.64, 0.1 + 1.6 * u, -0.45) * KAT(0.62 * (1 - u), 0, m) -- flaga: oparta o ramię, w górze powiewa na boki
end

---------------------------------------------------------------- tabliczki: stoją schowane za oparciem i wyjeżdżają nad ostatni rząd, przodem do nadbiegającego gracza
function K.tablica(b, u, t) -- b = { bok, z, wys, tyl }; u: 0–1 → miejsce względem jej kryjówki (przód w −Z, na boisko)
	local x = gladko(clamp(u * 1.25 - (if b.z > -10 then 0.25 else 0), 0, 1)) -- bliższa bramki pierwsza
	local w = max(0, 2 * x - 1) -- obraca się i wysuwa dopiero nad oparciem
	return CF(0, b.wys * x, b.tyl * w) * KAT(0, b.bok * 0.66 * w, 0.05 * x * sin(t * 3.1 + b.z))
end

---------------------------------------------------------------- konfetti: i-ta kostka z puli; lata z obu trybun i wpada w ziemię, więc nie musi gasnąć
local C = L.KONFETTI
local function los(i, k)
	local x = sin(i * 127.1 + k * 311.7) * 43758.5453
	return x - floor(x)
end
function K.konfettiTrwa(d) return d.golT < (d.klasa.razy - 1) * C.co + C.trwa end
local losy = {} -- [kostka i wystrzał] = sześć liczb 0–1, liczone raz
local function wylosuj(q)
	local w = {}
	for e = 1, 6 do w[e] = los(q, e) end
	losy[q] = w
	return w
end
function K.konfetti(i, d) -- → x, y, z (układ pasa), kąt; nil: ta kostka czeka
	if i > d.klasa.ile then return nil end
	local nr = min(floor(d.golT / C.co), d.klasa.razy - 1)
	local w = losy[i + 40 * nr] or wylosuj(i + 40 * nr)
	local t = d.golT - nr * C.co - 0.25 * w[1]
	if t < 0 then
		if nr == 0 then return nil end
		t = 0
	end
	local s = if i % 2 == 0 then 1 else -1
	local lot = (1 - exp(-1.5 * t)) / 1.5 -- opór powietrza: szybki start, potem powolne opadanie
	return s * (TR.x + 1 - (7.5 + 13.5 * w[2]) * lot), 4.5 + (17 + 9 * w[3]) * lot - (3.2 + w[4]) * t * t, TR.z + TR.sk * (42 * w[5] ^ 1.3 - 31) + 5 * (w[6] - 0.5) * lot, 7 * t + i
end
return K
