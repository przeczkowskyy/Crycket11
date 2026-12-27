--!native
--!optimize 2
-- Sekretne zwierzaki (Katalog.SEKRETNE): ruch części, których nie znają zwykłe zasady ze Zwierzaki (RUCH), i życie w zagrodzie (ZYCIE).
--
-- RUCH[id](c, t, bieg, radosc, v, s, k) → CFrame względem stawu kości c albo nil (wtedy działa zwykła zasada)
--   c: kość ({ n = nazwa, typ = cztery pierwsze litery, z = −1 lewa / 1 prawa, nr = ostatni znak, staw }), v: pęd w górę (1…−1), s: to, co dostało Zwierzaki:ustaw, k: skala
-- GEST: Zwierzaki:ustaw(cf, { t, …, gest = { … } }) ustawia pozę sekretnego zwierzaka. Może jej użyć każda scena (zagroda, kapsuła). Liczby 0–1, jeśli nie napisano inaczej; brak pola = zwykły ruch:
--   aksolotl   fala: rozbłysk idzie przez skrzela od góry do dołu
--   flaming    okulary: zsunięte na dziób, widać oczy   taniec + takt (numer uderzenia z ułamkiem): skrzydła na zmianę   poza: oba skrzydła w górze   kula: dodatkowy obrót kuli (radiany)
--   kapibara   siad: łapy chowają się pod brzuch (tułów trzeba przy tym opuścić o 0,36 × k)   orbita: dodatkowy obrót planet (radiany)
--   leniwiec   stop: łapa w górze   zegar: sekundy dodane do zegara, zębatek i paciorków (−dt co klatkę zatrzymuje mu czas)
--   zacmienie  korona: promienie się rozchodzą (ujemna: zbierają się)   skrzydla: rozłożone
--   motyl      sila: ile gestu zamiast zwykłego machania   skrzydla, dolne: górna i dolna para (0 otwarte, 1 złożone, −0,2 odgięte do przodu)
--
-- ZYCIE: w zagrodzie każdy ma coś, co dzieje się stale, a co kilkanaście sekund popis, na który reagują sąsiedzi z tej samej zagrody. Woła to tylko Zagroda.luau:
--   Sekrety.nowy(p)                     -- nowy wpis zagrody; → czy to sekretny
--   Sekrety.przed(g, t, dt, blisko, q)  -- przed ruchem zwierzaków: popisy i sąsiedzi (p.tempo, p.lag, p.hop, p.poza, p.wisi); q: kamera w układzie zagrody
--   Sekrety.po(g, cf, t, blisko)        -- gdy zwierzaki już stoją: kostki efektów
--   Sekrety.zdejmij(g, p)   Sekrety.schowaj(g)   -- kostki wracają do puli
--   Sekrety.popis(p)                    -- popis zacznie się przy najbliższej okazji (próby, podgląd)
--   Sekrety.dzwiek = function(id, chwila, cf) -- jeśli ktoś ją ustawi, dostaje chwile popisów (tabele `chwile`), cf: miejsce w świecie
-- Koszt: najwyżej ILE kostek na zwierzaka i MAKS zwierzaków naraz, tylko z bliska; jedna pula, bez siatek, świateł i przezroczystości (kostka znika, bo maleje).
local L = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local V3, CF, KAT, OS, RGB = Vector3.new, CFrame.new, CFrame.Angles, CFrame.fromAxisAngle, Color3.fromRGB
local sin, cos, pi, max, min, abs, floor, rad, sqrt, exp, clamp, atan2 = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.rad, math.sqrt, math.exp, math.clamp, math.atan2
local los, gladko, sprezyscie, udzial = L.los, L.gladko, L.sprezyscie, L.udzial
local TAU = 2 * pi
local Sekrety = {}
local RUCH = {}
Sekrety.RUCH = RUCH
local POCHYL = KAT(0, 0, rad(-8)) * KAT(rad(-12), 0, 0) -- to samo pochylenie co orbita (Zwierzaki, ORBITA)
local POCHYL_1 = POCHYL:Inverse()

---------------------------------------------------------------- aksolotl
function RUCH.aksolotl(c, t, bieg, radosc, v, s, k)
	local f = s.gest and s.gest.fala
	if not f then return nil end
	local skrzela = c.typ == "Ogon" and c.faza > 0
	if not skrzela and string.sub(c.n, 1, 11) ~= "OczySkrzela" then return nil end
	local nr = tonumber(c.nr) or 1
	local a = max(0, 1 - abs(f - 0.22 - 0.28 * ((nr - 1) % 3)) / 0.26)
	a = a * a * (3 - 2 * a)
	if skrzela then return KAT(0, 0.10 * sin(t * 4 - c.faza), (if nr > 3 then 0.42 else -0.42) * a) end
	return CF(c.staw.Position.Unit * (0.20 * k * a))
end

---------------------------------------------------------------- flaming: wszystko w rytmie dwóch uderzeń na sekundę
local BIT = TAU * 1 -- skrzydła: jedna fala na dwa uderzenia
function RUCH.flaming(c, t, bieg, radosc, v, s, k)
	local typ, z, g = c.typ, c.z, s.gest
	if typ == "Skrz" then
		local w = 0.10 + 0.13 * sin(t * BIT + 0.5 * z) + bieg * 0.16 * sin(t * 2 * BIT) + radosc * (0.55 + 0.35 * sin(t * 3 * BIT))
		if g and g.taniec then w += (0.62 + 0.52 * z * cos(pi * g.takt) - w) * g.taniec end -- raz lewe, raz prawe
		if g and g.poza then w += (0.78 + 0.06 * sin(t * 9) - w) * g.poza end
		return KAT(0, 0, z * w)
	elseif typ == "Fred" then -- frędzle wiszą, więc kołyszą się za skrzydłem, trochę spóźnione
		local w = -0.06 - 0.13 * sin(t * BIT + 0.5 * z - 0.9) - radosc * 0.35 * sin(t * 3 * BIT - 0.9)
		if g and g.taniec then w -= 0.40 * z * cos(pi * g.takt - 0.8) * g.taniec end
		if g and g.poza then w -= 0.30 * g.poza end
		return KAT(0.10 * sin(t * BIT * 1.5 + z) - 0.45 * v, 0, z * w)
	elseif g and c.orbita and g.kula then
		return POCHYL * KAT(0, t * 0.9 + g.kula, 0) * POCHYL_1
	elseif g and g.okulary and c.n == "OczyOkulary" then
		return CF(0, -0.24 * k * g.okulary, -0.13 * k * g.okulary) * KAT(0.32 * g.okulary, 0, 0)
	end
	return nil
end

---------------------------------------------------------------- kapibara
function RUCH.kapibara(c, t, bieg, radosc, v, s, k)
	local g = s.gest
	if not g then return nil end
	if c.orbita and g.orbita then
		return POCHYL * KAT(0, t * 0.9 + g.orbita, 0) * POCHYL_1
	elseif c.typ == "Noga" and g.siad and g.siad > 0 then
		return CF(0, 0.34 * k * g.siad, 0)
	end
	return nil
end

---------------------------------------------------------------- leniwiec: wskazówki, zębatki, łapy nie puszczają zegara
-- wskazówka przeskakuje na następną kreskę i lekko się odbija; x: który to skok (z ułamkiem) → ile kresek
local function skok(x)
	local a = x % 1
	return floor(x) + (if a < 0.30 then 1 - (1 - a / 0.30) ^ 3 * cos(a * 21) else 1)
end
local ZEBATKI = {} -- [numer] = { oś, obroty na sekundę }
for i, w in { 0.34, -0.42, 0.50 } do
	local a = rad(120 * (i - 1) + 30)
	ZEBATKI[tostring(i)] = { POCHYL * V3(sin(a), 0, -cos(a)), w * TAU }
end
function RUCH.leniwiec(c, t, bieg, radosc, v, s, k)
	local typ, g = c.typ, s.gest
	local tz = t + (g and g.zegar or 0)
	if typ == "WskM" then
		return KAT(0, 0, skok(tz * 1.6) * TAU / 12)
	elseif typ == "WskG" then
		return KAT(0, 0, tz * 1.6 * TAU / 72)
	elseif typ == "Zeba" then
		local q = ZEBATKI[c.nr]
		return OS(q[1], tz * q[2])
	elseif c.orbita then
		return POCHYL * KAT(0, tz * 0.9, 0) * POCHYL_1
	elseif typ == "Reka" then
		local a = if g and g.stop and c.z < 0 then g.stop else 0
		return KAT(0, 0, -0.95 * c.z * a) * KAT(0.02 * sin(t * 0.9) + 1.38 * a, 0, c.z * 0.02 * sin(t * 0.9))
	elseif typ == "Ogon" then -- szlafmyca kiwa się powoli
		return KAT(0.04 * sin(t * 1.1), 0.05 * sin(t * 0.9), 0.07 * sin(t * 1.3 + 1) - 0.10 * radosc)
	end
	return nil
end

---------------------------------------------------------------- zacmienie
local PROMIENIE = {} -- [numer] = w którą stronę od środka tarczy wystaje promień korony
for i = 1, 9 do
	local a = rad(27 * (i - 1) - 18)
	PROMIENIE[tostring(i)] = V3(cos(a), sin(a), 0)
end
function RUCH.zacmienie(c, t, bieg, radosc, v, s, k)
	local g = s.gest
	if not g then return nil end
	if g.korona and g.korona ~= 0 and c.typ == "Ogon" and c.faza > 0 then
		return CF(PROMIENIE[c.nr] * (k * g.korona * (0.34 + (if g.korona > 0 then 0.13 * sin(t * 6 - c.faza * 2) else 0)))) * KAT(0, 0, 0.06 * sin(t * 3 - c.faza))
	elseif g.skrzydla and g.skrzydla > 0 and c.typ == "Skrz" then
		return KAT(0, 0, c.z * (0.06 + g.skrzydla * (0.30 + 0.09 * sin(t * 3.2)))) -- nie wyżej, bo zasłonią tarczę
	end
	return nil
end

---------------------------------------------------------------- motyl: skrzydła otwierają się jak księga, długo stoją otwarte, dolna para spóźnia się za górną
function RUCH.motyl(c, t, bieg, radosc, v, s, k)
	if c.typ == "Reka" then return KAT(0.05 * sin(t * 2.4), 0, 0) end -- łapki nie puszczają pryzmatu
	if c.typ ~= "Skrz" then return nil end
	local dolna, g = c.nr == "2", s.gest
	local f = t * 3.4 - (if dolna then 0.55 else 0)
	local wolno = (0.5 - 0.5 * cos(f)) ^ 2.4 -- 0 otwarte, 1 złożone
	local szybko = 0.5 - 0.5 * cos(f * 3)
	local x = wolno + (szybko - wolno) * max(bieg * 0.85, radosc)
	local kat = x * (1.02 - 0.22 * bieg) - 0.10
	if g and g.sila then kat += ((if dolna then g.dolne or g.skrzydla else g.skrzydla) * 1.32 - 0.10 - kat) * g.sila end
	return KAT(0, -c.z * kat, c.z * (0.05 * sin(f) + 0.03))
end

---------------------------------------------------------------- życie w zagrodzie
local ILE, MAKS = 14, 6
local PIERWSZY, CO_ILE, LOSOWO, ODDECH = 3, 11, 6, 1.2 -- po ilu sekundach pierwszy popis, ile przerwy do następnego (i ile losowo więcej), najmniejsza przerwa między popisami w jednej zagrodzie
local NEON, GLADKI = Enum.Material.Neon, Enum.Material.SmoothPlastic
local BM = Enum.BulkMoveMode.FireCFrameChanged
local SCHOWANA = CF(0, -60, 0)
local ZERO = V3(0, 0, 0)
local function N(r, g, b) return L.E(RGB(r, g, b)) end -- barwa świecąca, podana taka, jaką widać na ekranie
local ZYCIE = {}
Sekrety.ZYCIE = ZYCIE
Sekrety.ILE, Sekrety.MAKS = ILE, MAKS -- dla prób

-- jedna kostka: poz w układzie zagrody, boki w studach; zapisuje tylko to, co się zmieniło (bok dopiero, gdy różnicę widać: zapis Size co klatkę kosztuje telefon najwięcej)
local function daj(e, i, poz, x, y, z, barwa, neon)
	if min(x, y, z) < 0.05 then return end -- tak mała, że znika
	local c, r = e.cz[i], e.roz[i]
	if abs(r.X - x) + abs(r.Y - y) + abs(r.Z - z) > 0.01 + 0.01 * (x + y + z) then
		r = V3(x, y, z)
		e.roz[i], c.Size = r, r
	end
	if e.kol[i] ~= barwa then e.kol[i], c.Color = barwa, barwa end
	if e.neo[i] ~= neon then e.neo[i], c.Material = neon, if neon then NEON else GLADKI end
	e.cf[i] = poz
end
local function wPlocie(g, x, z, r) -- to, co leży na ziemi, nie wychodzi za płotek; r: połowa boku
	local a, b = g.hx + 0.6 - r, g.hz + 0.6 - r
	return clamp(x, -a, a), clamp(z, -b, b)
end
local function doPlotu(g, x, z, dx, dz) -- ile studów jest z punktu (x, z) do płotka w stronę (dx, dz)
	local a, b = g.hx + 0.4, g.hz + 0.4
	return max(0, min(if abs(dx) < 1e-3 then 1e3 else ((if dx > 0 then a else -a) - x) / dx, if abs(dz) < 1e-3 then 1e3 else ((if dz > 0 then b else -b) - z) / dz))
end
local function srodek(g, p, R) -- środek koła o promieniu R na ziemi: przy płotku odsuwa się od niego, więc koło jest zawsze całe
	local a, b = max(0, g.hx + 0.5 - R), max(0, g.hz + 0.5 - R)
	return clamp(p.x, -a, a), clamp(p.y, -b, b)
end
local function odleglosc(p, q) return max(0, sqrt((q.x - p.x) ^ 2 + (q.y - p.y) ^ 2) - q.r - p.r) end -- między brzegami dwóch zwierzaków
local function patrza(g, p, zasieg) -- część sąsiadów, którzy akurat stoją, odwraca się do niego i ogląda
	for i, q in g.p do
		if q ~= p and q.stan == "stoi" and odleglosc(p, q) < zasieg and los(i, p.sek.n) < 0.65 then
			q.cel, q.czas = atan2(-(p.x - q.x), -(p.y - q.y)), max(q.czas, 0.5)
		end
	end
end

---------------- aksolotl: pływa w bańce z wody i puszcza bąble. Popis: bańka pęka, obrót przez plecy, skrzela rozbłyskują falą, krople wracają i bańka znów jest cała
local WODA, WODA_J, PIANA, ROZ_W = N(60, 170, 255), N(140, 230, 255), N(255, 255, 255), N(255, 110, 205)
ZYCIE.aksolotl = { czas = 4.4, chwile = { { 0.70, "pekniecie" }, { 0.95, "obrot" }, { 2.95, "banka" } } }
function ZYCIE.aksolotl.ruch(e, p, g, t)
	local k, x, G = p.z.k, e.x, e.gest
	local h, kat = (0.68 + 0.08 * sin(t * 0.9 + e.nr)) * k, 0
	e.h = h + 1.45 * k -- środek bańki
	G.fala = nil
	if x then
		h += (0.60 * sin(pi * udzial(0.6, 2.3, x)) - 0.14 * sin(pi * udzial(0, 0.7, x))) * k
		kat = gladko(0.65, 2.15, x) * TAU
		if x > 0.55 and x < 3.05 then G.fala = (x - 0.55) * 1.2 % 1 end
		if x > 0.75 and x < 1.35 then -- ochlapani podskakują
			local a = udzial(0.75, 1.35, x)
			for _, q in g.p do if q ~= p and odleglosc(p, q) < 8 then q.hop = max(q.hop, 4 * a * (1 - a) * 0.5 * sqrt(q.z.k)) end end
		end
	end
	p.wisi = h
	p.poza = CF(0, h + 1.45 * k, 0) * KAT(kat, 0, 0) * CF(0, -1.45 * k, 0)
end
function ZYCIE.aksolotl.kostki(e, p, g, t, K)
	local k, x, m = p.z.k, e.x or 9, e.m
	local pekla = x >= 0.70 and x < 9
	local R = 1.92 * k * (if x < 0.70 then 1 - 0.12 * gladko(0, 0.6, x) else 1 + 0.14 * sin(pi * udzial(2.75, 3.25, x)))
	local sr = V3(p.x, max(e.h, 1.04 * R + 0.10 * k), p.y) -- bańka nie wchodzi w ziemię
	local plasko = CF(sr) * K -- na wprost kamery
	for i = 1, 8 do
		local a = i * TAU / 8
		local r = R * (1 + 0.035 * sin(t * 2.4 + 2 * a))
		local cel = plasko * KAT(0, 0, a) * CF(r, 0, 0)
		local gr, dl = 0.17 * k * m, 0.85 * r * m
		local gz = gr
		if pekla and x < 2.95 then
			local u, wr = x - 0.70, gladko(2.05, 2.95, x)
			local d, w = K * V3(cos(a), sin(a), 0), 0.75 + 0.5 * los(i, e.n)
			local q = sr + d * (R + 1.5 * k * w * (1 - exp(-2.2 * u))) + V3(0, (1.5 * w * u - 2.7 * u * u) * k, 0)
			local y0 = 0.13 * k
			local lezy = clamp((y0 + 0.25 * k - q.Y) / (0.25 * k), 0, 1) -- na ziemi rozlewa się w kałużę
			local bok = (0.36 + 0.16 * lezy) * k * m
			local qx, qz = wPlocie(g, q.X, q.Z, bok / 2)
			q = V3(qx, max(q.Y, y0), qz)
			local zw = gladko(0, 0.22, u) * (1 - wr)
			cel = CF(q:Lerp(cel.Position, wr)) * cel.Rotation:Lerp(CFrame.identity, lezy * gladko(0.20, 0.42, u) * (1 - gladko(2.05, 2.40, x))) -- kładzie się dopiero jako kostka, bo długi bok wszedłby w ziemię
			gr, dl, gz = gr + (bok - gr) * zw, dl + (bok * (1 - 0.55 * lezy) - dl) * zw, gr + (bok - gr) * zw
			local pod = (abs(cel.RightVector.Y) * gr + abs(cel.UpVector.Y) * dl + abs(cel.LookVector.Y) * gz) / 2 - cel.Y
			if pod > 0 then cel += V3(0, pod, 0) end -- toczy się po ziemi, a nie w niej
		end
		daj(e, i, cel, gr, dl, gz, if i % 2 == 0 then WODA else WODA_J, true)
	end
	local bl = (if pekla then sprezyscie(udzial(2.95, 3.35, x)) else 1) * k * m -- dwa białe odblaski na bańce
	daj(e, 9, plasko * KAT(0, 0, rad(134)) * CF(0.80 * R, 0, 0), 0.13 * bl, 0.56 * bl, 0.13 * bl, PIANA, true)
	daj(e, 10, plasko * KAT(0, 0, rad(106)) * CF(0.80 * R, 0, 0), 0.14 * bl, 0.16 * bl, 0.14 * bl, PIANA, true)
	local ck, sk = cos(p.kat), sin(p.kat)
	for i = 1, 4 do -- bąble z kącików pyszczka, raz z lewej, raz z prawej, żeby nie zasłaniały oczu
		local u = (t * 0.38 + i / 4 + e.nr * 0.37) % 1
		local b = k * m * (0.11 + 0.14 * u) * (if u > 0.94 then 1.5 * (1 - u) / 0.06 else min(1, u / 0.10))
		local bok, przod = ((0.70 + 0.45 * u) * (if i % 2 == 0 then 1 else -1) + 0.10 * sin(t * 3 + 2 * i)) * k, (1.30 - 0.5 * u) * k
		local q = V3(p.x + bok * ck - przod * sk, e.h + (1.60 * u - 0.10) * k, p.y - bok * sk - przod * ck)
		daj(e, 10 + i, CF(q) * K, b, b, b, if i == 2 then ROZ_W else WODA_J, true)
	end
end

---------------- flaming: każdy krok zapala kafel parkietu, kula rzuca plamy światła. Popis: parkiet 3 × 3, obroty na każde uderzenie, piruet i poza; sąsiedzi skaczą w rytm
local DISCO = { N(255, 60, 165), N(255, 205, 40), N(40, 205, 255), N(140, 95, 255), N(105, 230, 70), N(255, 130, 40) }
local START, TAKT = 0.90, 0.50 -- pierwsze uderzenie i co ile następne
local PARKIET = { { 0, 0 }, { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 }, { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } -- od środka
ZYCIE.flaming = { czas = 6.4, chwile = { { 0.12, "parkiet" }, { START, "takt" }, { 3.90, "piruet" }, { 4.90, "poza" }, { 5.05, "okulary" } } }
function ZYCIE.flaming.ruch(e, p, g, t, dt)
	local k, x, G = p.z.k, e.x, e.gest
	G.taniec, G.poza, G.okulary = nil, nil, nil
	G.kula = (G.kula or 0) + dt * (if x then 5 * gladko(0.2, 0.9, x) * (1 - gladko(5.6, 6.3, x)) else 0)
	if not x then
		p.poza, p.wisi = nil, 0
		return
	end
	local b = (x - START) / TAKT
	local obr, przech, h = 0, 0, 0
	if b >= 0 and b < 4 then -- ćwierć obrotu i podskok na każde uderzenie
		local a = b % 1
		obr, h = (floor(b) + gladko(0, 0.55, a)) * pi / 2, 0.75 * a * (1 - a) * k
	elseif b >= 4 and b < 6 then -- biodra w lewo, w prawo
		przech, h = 0.20 * sin((b - 4) * pi), 0.10 * abs(sin((b - 4) * pi)) * k
	elseif b >= 6 and b < 8 then -- piruet
		obr, h = gladko(6, 7.8, b) * 2 * TAU, 0.42 * sin(pi * udzial(6, 8, b)) * k
	end
	p.wisi = h
	p.poza = CF(0, h, 0) * KAT(0, obr, 0) * KAT(0, 0, przech)
	G.taniec, G.takt = gladko(-0.6, 0, b) * (1 - gladko(5.6, 6.2, b)), b
	G.poza = gladko(6, 6.8, b) * (1 - gladko(10.1, 10.9, b))
	G.okulary = gladko(8.1, 8.5, b) * (1 - gladko(9.7, 10.0, b))
	if b >= 1 and b < 9 then -- sąsiedzi łapią rytm od drugiego uderzenia
		local a = b % 1
		for _, q in g.p do
			if q ~= p then
				local d = odleglosc(p, q)
				if d < 14 then q.hop = max(q.hop, 4 * a * (1 - a) * (if b > 8 then 1.0 else 0.55) * sqrt(q.z.k) * (1 - 0.6 * d / 14)) end
			end
		end
	end
	patrza(g, p, 14)
end
function ZYCIE.flaming.kostki(e, p, g, t)
	local k, x, w = p.z.k, e.x, e.w
	local D = 0.84 * k
	w.kafle = w.kafle or {}
	if x then
		local b = (x - START) / TAKT
		local nr, puls = floor(max(b, 0)), if b >= 0 and b < 9 then (1 - b % 1) ^ 2 else 0
		w.po = true
		for i, o in PARKIET do
			local od, u = w.kafle[i], gladko(0.05 * i, 0.30 + 0.05 * i, x) -- kafle, które leżały na drodze, zjeżdżają się pod łapę
			local s = (if od then od[5] + (1 - od[5]) * u else sprezyscie(udzial(0.05 * i, 0.30 + 0.05 * i, x))) * (1 - gladko(6.10 - 0.05 * i, 6.38 - 0.03 * i, x))
			local cx, cz = p.x + o[1] * D * 1.05, p.y + o[2] * D * 1.05
			if od then cx, cz = od[1] + (cx - od[1]) * u, od[2] + (cz - od[2]) * u end
			cx, cz = wPlocie(g, cx, cz, D / 2)
			local wys = 0.18 + (if (o[1] + o[2] + nr) % 2 == 0 then 0.10 * k * puls else 0)
			daj(e, i, CF(cx, wys / 2 + 0.05, cz), D * s, wys, D * s, DISCO[(o[1] + 2 * o[2] + nr) % 6 + 1], true)
		end
	else
		local f = floor(p.faza)
		if w.po then -- po popisie zostaje jeden kafel, pod łapą
			table.clear(w.kafle)
			w.po, w.f, w.n, w.teraz = nil, f, w.n or 0, 1
			w.kafle[1] = { p.x, p.y, t, w.n, 0 }
		elseif p.bieg > 0.4 and f ~= w.f then -- wylądował
			w.f, w.n = f, (w.n or 0) + 1
			w.teraz = w.n % 9 + 1
			w.kafle[w.teraz] = { p.x, p.y, t, w.n, 0 }
		end
		for i = 1, 9 do
			local q = w.kafle[i]
			if not q then continue end
			local a = t - q[3]
			if i == w.teraz and p.bieg < 0.4 and a > 1 then q[3], a = t - 1, 1 end -- pod stojącym świeci dalej i zmienia barwę w rytmie
			local s = sprezyscie(udzial(0, 0.24, a)) * (1 - gladko(1.5, 2.0, a))
			q[5] = s
			if a > 2 then w.kafle[i] = nil end
			local cx, cz = wPlocie(g, q[1], q[2], D / 2)
			daj(e, i, CF(cx, 0.14, cz), D * s, 0.18, D * s, DISCO[(q[4] + (if i == w.teraz then floor(t) else 0)) % 6 + 1], true)
		end
	end
	local moc = if x then gladko(0.4, 1.0, x) * (1 - gladko(5.4, 6.2, x)) else 0
	for i = 1, 5 do -- plamy światła z kuli
		local a = i * TAU / 5 + t * 0.5 + (e.gest.kula or 0) * 0.30 * (if i % 2 == 0 then 1 else -0.8)
		local r = p.r * (1.12 + 0.75 * moc + (0.18 + 0.30 * moc) * sin(t * 0.8 + 2.3 * i))
		local bok = (0.30 + 0.28 * moc) * k
		local cx, cz = wPlocie(g, p.x + r * sin(a), p.y - r * cos(a), bok / 2)
		daj(e, 9 + i, CF(cx, 0.07 + 0.015 * i, cz) * KAT(0, a, 0), bok, 0.12, bok, DISCO[(i + floor(t * (if x then 2 else 0.5))) % 6 + 1], true)
	end
end

---------------- kapibara: kamyki unoszą się przy niej, jakby nic nie ważyły. Popis: chowa łapy i zamyka oczy, planety przyspieszają, w górę idą kamyki, sąsiedzi i ona sama, potem wszystko miękko opada
local KAMYK = { RGB(120, 128, 190), RGB(88, 92, 158), RGB(150, 120, 205), RGB(66, 68, 128) }
local POLE, POLE_J = N(150, 80, 255), N(255, 130, 220)
ZYCIE.kapibara = { czas = 6.0, chwile = { { 0.15, "siada" }, { 1.05, "wznosi" }, { 4.15, "opada" }, { 5.10, "ziemia" } } }
function ZYCIE.kapibara.ruch(e, p, g, t, dt)
	local k, x, G = p.z.k, e.x, e.gest
	G.orbita, G.zgniot = G.orbita or 0, nil
	if not x then
		p.poza, p.wisi, G.siad, e.lekko = nil, 0, nil, 0
		return
	end
	local siad = gladko(0.15, 0.85, x) * (1 - gladko(5.30, 5.85, x))
	local lekko = gladko(1.0, 2.2, x) * (1 - gladko(4.1, 5.15, x))
	G.siad, G.zgniot, e.lekko = siad, 0.85 * siad, lekko
	G.orbita += dt * 8.5 * gladko(0.3, 1.8, x) * (1 - gladko(4.0, 5.4, x))
	p.wisi = (0.82 + 0.06 * sin(t * 2.1)) * k * lekko
	p.poza = CF(0, p.wisi - 0.36 * k * siad, 0) * KAT(0, 0, 0.05 * lekko * sin(t * 1.4))
	for _, q in g.p do
		if q ~= p then
			local d = odleglosc(p, q)
			if d < 15 then q.cU = max(q.cU, lekko * (1 - 0.7 * d / 15) * (1.5 + 0.7 * q.z.k)) end
		end
	end
end
function ZYCIE.kapibara.kostki(e, p, g, t)
	local k, x, w, m, lekko = p.z.k, e.x or 9, e.w, e.m, e.lekko or 0
	w.kam = w.kam or {}
	local dt = clamp(t - (w.t or t), 0, 0.2)
	w.t = t
	local orb = e.gest.orbita or 0
	for i = 1, 8 do
		local l1, l2 = los(i, 3), los(i, 8)
		local a = i * TAU / 8 + t * 0.20 + orb * 0.16
		local r = p.r * (1.00 + 0.26 * l1) + 0.25 * k * lekko * sin(t * 1.1 + 2 * i)
		local cel = V3(p.x + r * sin(a), (0.20 + 0.22 * l2 + 0.07 * sin(t * 1.6 + 2 * i)) * k + (0.65 + 0.75 * l2) * k * lekko, p.y + r * cos(a))
		local q = w.kam[i] or cel
		q = q:Lerp(cel, 1 - exp(-3.2 * dt)) -- gdy idzie, kamyki płyną za nią z opóźnieniem
		w.kam[i] = q
		local b = (0.16 + 0.18 * l1) * k * m
		daj(e, i, CF(q) * KAT(t * (0.5 + l1), t * (0.7 + l2), i), b, b, b, KAMYK[i % 4 + 1], false)
	end
	-- krąg na ziemi: sześć kresek ściąga się do niej, a przy lądowaniu rozchodzi się falą
	local fala = gladko(5.05, 5.95, x)
	local moc = gladko(0.05, 0.8, x) * (1 - gladko(5.45, 5.95, x))
	local r = p.r * (2.0 - 0.85 * gladko(0.05, 1.1, x) + 1.0 * fala)
	for i = 1, 6 do
		local a = i * TAU / 6 + t * 0.35 + orb * 0.10
		local cx, cz = wPlocie(g, p.x + r * sin(a), p.y + r * cos(a), 0.2 * k)
		daj(e, 8 + i, CF(cx, 0.12, cz) * KAT(0, a, 0), (1.15 + 0.18 * sin(t * 5 + 2 * i)) * k * moc, 0.16, 0.21 * k * moc, if i % 2 == 0 then POLE else POLE_J, true)
	end
end

---------------- leniwiec: chodzi najwolniej ze wszystkich, a dookoła niego sypie się złoty piasek. Popis: łapa w górę i „stop”: zegar na ziemi staje, sąsiedzi zastygają na dwie sekundy, potem czas dogania
local PIASEK, PIASEK_J, WSKAZ = N(255, 165, 30), N(255, 220, 90), N(255, 246, 200)
local STOP, RUSZA = 0.95, 3.10
local WSKAZOWKI = { { 1, 1.26, 0.20 }, { 1 / 12, 1.02, 0.32 } } -- { obroty, długość (× p.r), grubość (× k) }
ZYCIE.leniwiec = { czas = 5.4, wolny = 0.5, chwile = { { 0.10, "tyka" }, { STOP, "stop" }, { RUSZA, "rusza" } } }
function ZYCIE.leniwiec.ruch(e, p, g, t, dt, q)
	local x, G = e.x, e.gest
	G.zegar, G.stop, p.wisi = G.zegar or 0, nil, 0
	if not x then
		p.poza, e.w.kat = nil, nil
		return
	end
	e.w.kat = e.w.kat or atan2(-(q.X - p.x), -(q.Z - p.y)) -- zegar na ziemi: dwunasta jest najbliżej patrzącego, bo tam nic nie zasłania wskazówek
	local st = gladko(0.35, 0.90, x) + 0.10 * sin(pi * udzial(0.80, 1.15, x)) -- łapa trochę przestrzeli
	G.stop = st * (1 - gladko(RUSZA, RUSZA + 0.5, x))
	G.zegar += dt * (if x < STOP then 6 * x elseif x < RUSZA then -1 elseif x < RUSZA + 1.5 then 10 * sin(pi * (x - RUSZA) / 1.5) else 0)
	p.poza = KAT(0.05 * G.stop, 0, 0.04 * G.stop)
	if x >= STOP and x < RUSZA then
		for _, s in g.p do if s ~= p and odleglosc(p, s) < 15 then s.cT = 0.06 end end
	end
end
function ZYCIE.leniwiec.kostki(e, p, g, t)
	local k, x, w = p.z.k, e.x, e.w
	if not x then -- piasek: ziarno spada, chwilę leży i maleje
		w.ziarna = w.ziarna or {}
		for i = 1, 6 do
			local f = t * 0.42 + i / 6
			local u, nr = f % 1, floor(f)
			local q = w.ziarna[i]
			if not q or q[1] ~= nr then
				local a, r = los(i, nr) * TAU, p.r * (0.92 + 0.22 * los(nr, i))
				q = { nr, p.x + r * sin(a), p.y + r * cos(a) }
				w.ziarna[i] = q
			end
			local pada = min(1, u / 0.26)
			local b = (0.13 + 0.07 * los(i, 4)) * k * min(1, u / 0.05) * (1 - gladko(0.62, 1, u))
			daj(e, i, CF(q[2], max(1.15 * k * (1 - pada * pada), b / 2), q[3]) * KAT(0, 5 * los(i, nr) + 3 * pada, 0), b, b, b, if i % 2 == 0 then PIASEK else PIASEK_J, true)
		end
		return
	end
	local R, kat = min(p.r * 1.42, g.hx), w.kat or 0
	local sx, sz = srodek(g, p, R * 1.08)
	local B = CF(sx, 0, sz) * KAT(0, kat, 0)
	local stoi = x >= STOP and x < RUSZA
	local blysk = if x >= STOP then 1 - udzial(STOP, STOP + 0.35, x) else 0 -- chwila „stop”: kreski podskakują i bieleją
	for i = 1, 12 do
		local a = i * TAU / 12
		local s = sprezyscie(udzial(0.06 * i, 0.06 * i + 0.22, x)) * (1 - gladko(4.40 + 0.05 * i, 4.65 + 0.05 * i, x))
		local duza = i % 3 == 0
		local r = R * (1 + 0.45 * gladko(4.40 + 0.05 * i, 4.85 + 0.05 * i, x))
		local q = (B * KAT(0, -a, 0) * CF(0, 0, -r)).Position
		local cx, cz = wPlocie(g, q.X, q.Z, 0.43 * k * min(s, 1))
		local odlicz = x > STOP + (RUSZA - STOP) * i / 12 -- dwie sekundy ciszy: kreski gasną po kolei, a gdy czas rusza, zapalają się razem
		if x >= STOP and x < RUSZA + 0.3 then s *= 1 - 0.55 * (if stoi then (if odlicz then udzial(0, 0.12, x - STOP - (RUSZA - STOP) * i / 12) else 0) else 1 - sprezyscie(udzial(RUSZA, RUSZA + 0.3, x))) end
		s *= 1 + 0.45 * blysk
		daj(e, i, CF(cx, 0.13 + 0.45 * k * blysk * (1 - blysk) * 2, cz) * KAT(0, kat - a, 0), (if duza then 0.44 else 0.25) * k * s, 0.18, (if duza then 0.86 else 0.50) * k * s, if blysk > 0.35 then WSKAZ elseif duza then PIASEK_J else PIASEK, true)
	end
	-- wskazówki: dobiegają do dwunastej, drżą, a potem nadrabiają
	local obr = if x < STOP then -1.25 * TAU * (1 - gladko(0, STOP, x) ^ 0.7) elseif stoi then 0.035 * sin(t * 40) * max(0, 1 - x % 0.5 / 0.12) else 3 * TAU * gladko(RUSZA, 4.55, x)
	local s = gladko(0.05, 0.35, x) * (1 - gladko(4.55, 4.95, x))
	for i, q in WSKAZOWKI do
		local dl = q[2] * p.r * s
		daj(e, 12 + i, B * KAT(0, -obr * q[1], 0) * CF(0, 0.11 + 0.02 * i, -dl / 2), q[3] * k * s, 0.16, dl, WSKAZ, true)
	end
end

---------------- zacmienie: iskry ciągną po spirali do tarczy za głową. Popis: rozlewa się okrągły cień ze złotym brzegiem, korona się otwiera, na końcu błysk na brzegu jak przy prawdziwym zaćmieniu
local CIEN, ZLOTO, ZLOTO_J = RGB(16, 10, 30), N(255, 176, 40), N(255, 232, 140)
ZYCIE.zacmienie = { czas = 5.6, chwile = { { 0.10, "cien" }, { 1.25, "korona" }, { 4.05, "pierscien" }, { 4.60, "swiatlo" } } }
function ZYCIE.zacmienie.ruch(e, p, g, t, dt, q)
	local k, x, G = p.z.k, e.x, e.gest
	G.korona, G.skrzydla = nil, nil
	if not x then
		p.poza, p.wisi, e.moc, e.w.kat = nil, 0, 0, nil
		return
	end
	e.w.kat = e.w.kat or atan2(-(q.X - p.x), -(q.Z - p.y)) -- cień leży jedną ścianą do patrzącego
	local otw = (if x < 1.25 then 0 else sprezyscie(udzial(1.25, 1.75, x))) * (1 - gladko(4.45, 5.2, x))
	G.korona = otw - 0.55 * sin(pi * udzial(0.1, 1.3, x))
	G.skrzydla = max(0, otw)
	e.moc = otw
	p.wisi = 0.20 * otw * k
	p.poza = CF(0, p.wisi, 0) * KAT(0.10 * otw, 0, 0)
	patrza(g, p, 16)
end
function ZYCIE.zacmienie.kostki(e, p, g, t, K)
	local k, x, w, moc = p.z.k, e.x, e.w, e.moc or 0
	local R, kat = min(p.r * 1.42, g.hx), w.kat or 0
	if x then
		local s = gladko(0.05, 1.15, x) * (1 - gladko(4.55, 5.35, x))
		local zl = gladko(0.15, 1.20, x) * (1 - gladko(4.70, 5.50, x)) -- na końcu złoty brzeg domyka się ostatni
		local cx, cz = srodek(g, p, R * 1.06)
		for i = 1, 4 do daj(e, i, CF(cx, 0.05 + 0.012 * i, cz) * KAT(0, kat + i * pi / 4, 0), 2 * R * s, 0.10, 0.83 * R * s, CIEN, false) end -- cztery skrzyżowane płyty to dokładnie ośmiokąt
		for i = 1, 8 do
			local a = kat + i * TAU / 8
			local r = R * 1.02 * zl
			local gr = (0.12 + 0.07 * moc + 0.03 * sin(t * 6 - 2 * a) * moc) * k * min(1, zl * 3)
			if zl > 0.02 then daj(e, 4 + i, CF(cx - r * sin(a), 0.14, cz - r * cos(a)) * KAT(0, a, 0), 0.845 * r, 0.18, gr, if i % 2 == 0 then ZLOTO else ZLOTO_J, true) end
		end
		w.kon = t
		local u = udzial(4.00, 4.80, x)
		if u > 0 and u < 1 then -- zamiast iskier: błysk przebiega po złotym brzegu przed smokiem
			local f, sg = 0.95 - 1.9 * u, k * sin(pi * u)
			local d = 1.02 * R * zl / cos((f + TAU / 16) % (TAU / 8) - TAU / 16)
			local gw = CF(cx - d * sin(kat + f), 0.45 * sg, cz - d * cos(kat + f)) * K
			daj(e, 13, gw * KAT(0, 0, pi / 4), 0.42 * sg, 0.42 * sg, 0.42 * sg, PIANA, true)
			daj(e, 14, gw * CF(0, 0.30 * sg, 0), 0.10 * sg, 1.50 * sg, 0.10 * sg, ZLOTO_J, true) -- pionowy promień; poziomym jest sam brzeg
			return
		end
	end
	-- iskry: z ziemi po spirali do środka tarczy
	w.f = (w.f or 0) + clamp(t - (w.t or t), 0, 0.2) * (0.30 + 0.45 * moc)
	w.t = t
	local ck, sk = cos(p.kat), sin(p.kat)
	for i = 1, 3 do
		local maleje = if i > 1 then 1 elseif x then 1 - x / 0.15 else min(1, (t - (w.kon or 0)) / 0.4) -- pierwszej iskrze kostkę zabiera na czas popisu złoty brzeg
		if maleje <= 0 then continue end
		local f = w.f + i / 3
		local u = f % 1
		local r = p.r * (1.15 + 0.45 * moc) * (1 - u) ^ 0.8
		local a = i * 2.1 + 5.5 * u + floor(f) * 1.7
		local b = (0.24 - 0.10 * u) * k * min(1, u / 0.08) * min(1, (1 - u) / 0.12) * e.m * maleje
		local qx, qz = wPlocie(g, p.x + 0.62 * k * sk * u + r * sin(a), p.y + 0.62 * k * ck * u + r * cos(a), b)
		daj(e, 11 + i, CF(qx, (0.25 + 2.1 * u * u) * k, qz) * KAT(t * 3, t * 4, 0), b, b, b, if i == 2 then ZLOTO_J else ZLOTO, true)
	end
end

---------------- motyl: gdy leci, sypią się za nim szkiełka w kolejnych barwach tęczy, a gdy przystanie, wyrastają kwiaty. Popis: składa skrzydła, otwiera je jednym ruchem i rzuca na ziemię witraż
local TECZA = { N(255, 70, 95), N(255, 135, 40), N(255, 205, 45), N(120, 220, 60), N(40, 205, 165), N(50, 165, 255), N(125, 95, 255), N(255, 85, 200) }
local LODYGA, PYLEK = RGB(60, 160, 70), N(255, 225, 90)
local PLATKI = { RGB(255, 110, 170), RGB(150, 120, 255), RGB(255, 170, 70), RGB(90, 190, 255) }
-- witraż: { kąt od boku ku patrzącemu, długość, szerokość, barwa }; promienie jednego skrzydła, drugie to odbicie; kolejność, w jakiej strzelają
local WITRAZ = { { rad(5), 1.85, 0.48, 4 }, { rad(25), 2.25, 0.52, 3 }, { rad(-16), 1.50, 0.44, 5 }, { rad(45), 2.45, 0.54, 2 }, { rad(-38), 1.40, 0.42, 6 }, { rad(66), 2.30, 0.52, 1 }, { rad(-60), 1.20, 0.40, 7 } }
local TECZA_J = { N(255, 170, 180), N(255, 200, 150), N(255, 238, 160), N(195, 248, 160), N(160, 245, 220), N(165, 220, 255), N(200, 185, 255), N(255, 185, 235) }
local KWIATY = { { 0.62, 9, 0.10 }, { -0.70, 12, 0.35 }, { 1.45, 1, 1.75 }, { -1.55, 4, 2.0 } } -- { kąt od przodu, pierwsza kostka, po ilu sekundach postoju }
ZYCIE.motyl = { czas = 6.0, chwile = { { 0.10, "sklada" }, { 1.30, "otwiera" }, { 1.45, "witraz" }, { 4.55, "gasnie" } } }
local function para(y) -- skrzydło: złóż, zatrzymaj, otwórz jednym ruchem z odbiciem, potem oddychaj
	if y < 1.30 then return gladko(0.05, 1.05, y) end
	return 1 - 1.18 * sprezyscie(udzial(1.30, 1.72, y)) + (0.18 + 0.10 * (0.5 - 0.5 * cos((y - 1.72) * 3.2))) * gladko(1.72, 2.5, y)
end
function ZYCIE.motyl.ruch(e, p, g, t)
	local k, x, G = p.z.k, e.x, e.gest
	G.sila = nil
	if not x then
		p.poza, p.wisi = nil, 0
		return
	end
	G.sila = gladko(0, 0.35, x) * (1 - gladko(4.9, 5.7, x))
	G.skrzydla, G.dolne = para(x), para(x - 0.09)
	p.wisi = 0.42 * gladko(0.4, 1.9, x) * (1 - gladko(4.6, 5.8, x)) * k
	p.poza = CF(0, p.wisi, 0)
	if x > 1.35 and x < 1.95 then
		local a = udzial(1.35, 1.95, x)
		for _, q in g.p do if q ~= p and odleglosc(p, q) < 14 then q.hop = max(q.hop, 4 * a * (1 - a) * 0.75 * sqrt(q.z.k)) end end
	end
	patrza(g, p, 16)
end
function ZYCIE.motyl.kostki(e, p, g, t, K)
	local k, x, w, m = p.z.k, e.x, e.w, e.m
	local ck, sk = cos(p.kat), sin(p.kat)
	w.szkla, w.kwiaty, w.n = w.szkla or {}, w.kwiaty or {}, w.n or 0
	if x and x > 1.35 then -- witraż na ziemi, pod motylem i przed nim
		for i, q in WITRAZ do
			local od = 1.42 + 0.055 * i
			local s = sprezyscie(udzial(od, od + 0.34, x)) * (1 - gladko(4.55 + 0.07 * (8 - i), 4.92 + 0.07 * (8 - i), x))
			local jasny = (x * 1.4 + q[1] * 0.45) % 1.6 < 0.22 and x < 4.5 -- odblask przebiega wachlarz od tyłu do przodu
			for j = 1, 2 do
				local kat = p.kat + (if j == 1 then pi / 2 - q[1] else q[1] - pi / 2)
				local dx, dz = -sin(kat), -cos(kat)
				local ox, oz = p.x - 0.25 * k * sk + 0.50 * k * dx, p.y - 0.25 * k * ck + 0.50 * k * dz
				local dl = min(q[2] * k * s, doPlotu(g, ox, oz, dx, dz))
				daj(e, 2 * i - 2 + j, CF(ox + dx * dl / 2, 0.08 + 0.02 * i, oz + dz * dl / 2) * KAT(0, kat, 0), q[3] * k * min(1, 0.4 + 0.6 * s), 0.12, dl, if jasny then TECZA_J[q[4]] else TECZA[q[4]], true)
			end
		end
		table.clear(w.szkla)
		table.clear(w.kwiaty)
		return
	end
	-- szkiełka
	if p.bieg > 0.35 and not x and t - (w.ost or 0) > 0.17 then
		w.ost, w.n = t, w.n + 1
		local i, a = w.n % 8 + 1, los(w.n, 5) - 0.5
		if not w.szkla[i] and not (w.kwiaty[3] and i <= 3) and not (w.kwiaty[4] and i >= 4 and i <= 6) then
			w.szkla[i] = { p.x + (0.45 * sk + 1.7 * a * ck) * k, (1.3 + 1.1 * los(w.n, 9)) * k, p.y + (0.45 * ck - 1.7 * a * sk) * k, t, TECZA[w.n % 8 + 1] }
		end
	end
	local gasnie = if x then 1 - gladko(0, 0.5, x) else 1
	for i = 1, 8 do
		local q = w.szkla[i]
		if not q then continue end
		local a = t - q[4]
		if a > 1.7 then
			w.szkla[i] = nil
			continue
		end
		local b = 0.34 * k * min(1, a / 0.12) * (1 - gladko(1.1, 1.7, a)) * gasnie * m
		daj(e, i, CF(q[1] + 0.18 * k * sin(a * 5 + i), max(q[2] - 0.95 * k * a, 0.1 * k), q[3]) * KAT(a * 2.2 + i, a * 3 + i, 0.6), b, b, 0.24 * b, q[5], true)
	end
	-- kwiaty: łodyga, płatki, pyłek; zawsze przodem do patrzącego
	local stoi = p.stan ~= "idzie" and p.bieg < 0.3 and not x
	w.od = if stoi then w.od or t else nil
	local o = K.LookVector
	local przodem = atan2(-o.X, -o.Z)
	for j, q in KWIATY do
		local f = w.kwiaty[j]
		if not f and stoi and t - w.od > q[3] and not (w.szkla[q[2]] or w.szkla[q[2] + 1] or w.szkla[q[2] + 2]) then
			local a, r = p.kat + q[1], p.r * (1.02 + 0.12 * los(j, floor(t)))
			local cx, cz = wPlocie(g, p.x - r * sin(a), p.y - r * cos(a), 0.3 * k)
			f = { cx, cz, t, false, PLATKI[(j + floor(t)) % 4 + 1] }
			w.kwiaty[j] = f
		end
		if not f then continue end
		if not stoi and not f[4] then f[4] = t end
		local s = sprezyscie(udzial(0, 0.40, t - f[3]))
		if f[4] then
			if t - f[4] > 0.45 then
				w.kwiaty[j] = nil
				continue
			end
			s *= 1 - gladko(0, 0.45, t - f[4])
		end
		local h = (0.60 + 0.12 * (j % 2)) * k * s
		local dol = CF(f[1], 0, f[2]) * KAT(0, przodem, 0.10 * sin(t * 2 + j))
		daj(e, q[2], dol * CF(0, h / 2, 0), 0.10 * k * s, h, 0.10 * k * s, LODYGA, false)
		daj(e, q[2] + 1, dol * CF(0, h, 0) * KAT(0, 0, pi / 4), 0.44 * k * s, 0.44 * k * s, 0.14 * k * s, f[5], false)
		daj(e, q[2] + 2, dol * CF(0, h, 0.05 * k), 0.19 * k * s, 0.19 * k * s, 0.16 * k * s, PYLEK, true)
	end
end

---------------------------------------------------------------- pula, popisy i sąsiedzi
local wolne, uzyte, numer = {}, 0, 0 -- uzyte: ile zwierzaków ma teraz swoje kostki
local function wez(e, dom)
	if uzyte >= MAKS then return false end
	uzyte += 1
	e.cz = table.create(ILE)
	for i = 1, ILE do
		local c = table.remove(wolne)
		if not c then
			c = Instance.new("Part")
			c.Name = "Sekret"
			c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow = true, false, false, false, false
		end
		c.CFrame = SCHOWANA
		c.Parent = dom
		e.cz[i], e.roz[i], e.kol[i], e.neo[i] = c, ZERO, nil, nil
	end
	return true
end
local function oddaj(e)
	if not e.cz then return end
	uzyte -= 1
	for _, c in e.cz do
		c.Parent = nil
		table.insert(wolne, c)
	end
	e.cz = nil
end

function Sekrety.nowy(p)
	local z = ZYCIE[p.id]
	if not z then return false end
	numer += 1
	p.sek = { z = z, nr = numer, n = 0, czeka = PIERWSZY + 3 * los(numer, 1), gest = {}, w = {}, cf = table.create(ILE, SCHOWANA), sw = table.create(ILE, SCHOWANA), roz = {}, kol = {}, neo = {}, m = 1 }
	p.gest, p.wolny = p.sek.gest, z.wolny
	return true
end
function Sekrety.zdejmij(g, p)
	if not p.sek then return end
	oddaj(p.sek)
	p.sek = nil
	if g.popis == p then g.popis = nil end
end
function Sekrety.schowaj(g)
	for _, p in g.p do if p.sek then oddaj(p.sek) end end
end
function Sekrety.popis(p) if p.sek and not p.sek.x then p.sek.czeka = -1e3 end end

function Sekrety.przed(g, t, dt, blisko, q)
	local jest, kto, naj = false, nil, 0
	for _, p in g.p do
		p.cU, p.cT, p.hop = 0, 1, 0 -- uniesienie, tempo i podskok, o które proszą popisy
		local e = p.sek
		if not e then continue end
		jest = true
		if e.x then
			local bylo = e.x
			e.x += dt
			if Sekrety.dzwiek then
				for _, c in e.z.chwile do if bylo < c[1] and e.x >= c[1] then Sekrety.dzwiek(p.id, c[2], g.Swiat.lobby() * g.miejsce * CF(p.x, 0.5 * p.z.wys, p.y)) end end
			end
			if e.x >= e.z.czas then
				e.x, e.czeka = nil, CO_ILE + LOSOWO * los(e.nr, e.n)
				g.popis, g.wolnyOd = nil, t + ODDECH
				p.stan, p.czas = "stoi", 1 + los(e.n, e.nr)
			end
		elseif blisko then
			e.czeka -= dt
			if e.czeka < naj and p.stan ~= "radosc" and p.wejscie >= 1 then kto, naj = p, e.czeka end -- pierwszy ten, kto czeka najdłużej
		end
	end
	if kto and not g.popis and t >= (g.wolnyOd or 0) then
		g.popis = kto
		kto.sek.x, kto.sek.n = 1e-3, kto.sek.n + 1
		kto.stan, kto.czas = "popis", 1e9
	end
	for _, p in g.p do
		local e = p.sek
		if not e then continue end
		if e.x then -- przodem do patrzącego
			local r = (atan2(-(q.X - p.x), -(q.Z - p.y)) - p.kat + pi) % TAU - pi
			p.kat += r * (1 - exp(-5 * dt))
		end
		e.z.ruch(e, p, g, t, dt, q)
	end
	for i, p in g.p do -- sąsiedzi: miękko do celu, a zaległy czas odrabiają prawie trzy razy szybciej
		local u, lag = p.unies or 0, p.lag or 0
		u += (p.cU - u) * (1 - exp(-5 * dt))
		if u < 0.01 and p.cU == 0 then u = 0 end
		if p.cT < 1 then
			lag, p.tempo = lag + dt * (1 - p.cT), p.cT
		elseif lag > 0 then
			local d = min(lag, 1.8 * dt)
			lag, p.tempo = lag - d, 1 + d / max(dt, 1e-4)
		else
			p.tempo = nil
		end
		p.unies, p.lag = u, lag
		local a = min(1, u / (0.4 * p.z.k)) -- uniesiony kołysze się jak na wodzie
		local lekko = if u > 0 then CF(0, u, 0) * KAT(0.10 * a * sin(t * 1.7 + i), 0, 0.12 * a * sin(t * 1.3 + 2 * i)) else nil
		if not p.sek then
			p.poza, p.wisi = lekko, u
		elseif lekko then
			p.poza, p.wisi = if p.poza then lekko * p.poza else lekko, p.wisi + u
		end
		if u > 0 or lag > 0 then jest = true end
	end
	g.sek = jest
end

function Sekrety.po(g, cf, t, blisko)
	local K
	for _, p in g.p do
		local e = p.sek
		if not e then continue end
		if not blisko then
			oddaj(e)
			continue
		elseif not e.cz and not wez(e, g.dom) then
			continue
		end
		K = K or (cf:Inverse() * workspace.CurrentCamera.CFrame).Rotation -- obrót kamery w układzie zagrody
		for i = 1, ILE do e.cf[i] = SCHOWANA end
		e.m = 1 - (p.prze or 0) -- olbrzym zasłania kotka: to, co wisi wysoko, też robi miejsce
		e.z.kostki(e, p, g, t, K)
		for i = 1, ILE do e.sw[i] = cf * e.cf[i] end
		workspace:BulkMoveTo(e.cz, e.sw, BM)
	end
end

return Sekrety
