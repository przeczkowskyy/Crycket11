--!native
--!optimize 2
-- Sekretne zwierzaki (Katalog.SEKRETNE) i bohaterowie filmu (Katalog.BOHATEROWIE): ruch części, których nie znają zwykłe zasady ze Zwierzaki (RUCH), i życie w zagrodzie (ZYCIE).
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
--   dwojka     mina: 0 zwykła, 1 zdziwiona, 2 roześmiana   dziob: otwarty   skrz: płetwy w górze   siad: łapki przed sobą (tułów opuścić o 0,155 × k)   kop: prawa łapka do przodu (ujemne: zamach)   wiatr: mocniejszy szalik
--              slizg: jedzie na brzuchu (łapki przebierają za nim)   skrzL, skrzP: jedna płetwa osobno, { ile tej pozy, w górę, do przodu (radiany) } (używa ich Przewodnik.luau)
--   dama       pozy = { wachlarz, smiech, druty, garda = waga }: ustawienie ośmiu ramion   smiech: oczy ∩∩ i trzęsąca się kokarda   usta: otwarte   zamkn: duże oczy zamknięte   oczka: ile małych oczu jest otwartych (0–6)
--              druty: ręce dziergają   lap: sekundy od chwili, gdy zaczyna łapać (ręka po ręce co 0,085 s)
--   jedynka    rece = { stop, gora, lapie, klask, bije, zamach, jeden, szczypie, oczy, biodro = waga }: ustawienie obu rąk, lewa / prawa = { … }: jednej   bark: o ile kostek w górę
--              mina: 0 zwykła, 1 zdziwiona, 2 roześmiana, 3 bojowa (oczy świecą), 4 we łzach   szczeka: otwarta   brwi: o ile kostek w górę   oko: przesunięcie źrenic (Vector3 w kostkach)   zez   rozkrok
--   dziewiatka merda: ogony się cieszą   wachlarz: 1 rozłożone, 0 złożone w jeden   mina: 0 zwykła, 1 wzruszona, 2 zawstydzona   oko: przesunięcie źrenic   korona: o ile kostek w górę
--              lewa, prawa: ręka, { ile tej pozy, do przodu, w bok, skręt (radiany) }   kop: prawa noga do przodu (ujemne: zamach)   rozkrok   krzywo: przechylona korona (radiany)
--              podbij: { [ogon] = ile }: ten ogon idzie w górę (ujemne: opada)   polowa: ogony 6–9 chowają się za środkowym
--   każdy      glowa: dodatkowy obrót głowy (CFrame)   zgniot: 0–1 (oba tylko w zagrodzie; w kapsule robi to scena)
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

---------------------------------------------------------------- dwojka (bohater filmu): maleńki pingwin w szaliku, który zawsze powiewa; trzy miny, siad, kopnięcie „pof”
function RUCH.dwojka(c, t, bieg, radosc, v, s, k)
	local n, typ, z, g = c.n, c.typ, c.z, s.gest
	if typ == "Oczy" then
		if n == "OczyDziob" then
			local a = if g and g.dziob then g.dziob else 0.7 * radosc
			return if a > 0.01 then CF(0, -0.035 * k * a, 0) * KAT(-0.38 * a, 0, 0) else nil
		end
		local mina = if g and g.mina then g.mina elseif radosc > 0.4 then 2 else 0 -- 0 zwykła, 1 zdziwiona, 2 roześmiana
		local widac = if n == "OczySzok" then mina == 1 elseif n == "OczySmiech" then mina == 2 else mina == 0
		return CF(0, 0, if widac then -0.02 * k else 0.30 * k) -- mina, której nie widać, stoi w głębi głowy; ta widoczna ciut przed twarzą, bo przy zgnieceniu z zadartą głową chowała się pod nią
	elseif string.sub(n, 1, 9) == "OgonSzali" then -- szalik: drugi kawałek spóźnia się za pierwszym
		local dalej = n == "OgonSzalik2"
		local w, f = min(1.6, 0.55 + 0.7 * bieg + (g and g.wiatr or 0)), if dalej then 1.0 else 0
		local m = if dalej then 1.7 else 1
		return KAT(0.10 * m * w * sin(t * 3.1 - f), (0.15 * sin(t * 3.7 - f) - 0.10) * m * w, (0.13 * sin(t * 4.3 - f) * w + 0.20 * max(0, 1 - w)) * m)
	elseif typ == "Skrz" then
		local w = 0.05 + 0.04 * sin(t * 2.4) + bieg * (0.42 + 0.10 * sin(t * 11)) + radosc * (0.75 + 0.55 * sin(t * 24))
		if g and g.skrz then w += (1.55 - w) * g.skrz end
		local q = if not g then nil elseif z < 0 then g.skrzL else g.skrzP
		if q and q[1] > 0 then return KAT(0, z * q[3] * q[1], z * (w + (q[2] - w) * q[1])) end
		return KAT(0, 0, z * w)
	elseif typ == "Noga" and g then
		if g.slizg and g.slizg > 0 then return KAT(0.32 * g.slizg * sin(t * 13 + 1.6 * z), 0, 0.12 * z * g.slizg) end
		if g.kop and z > 0 and g.kop ~= 0 then return KAT(1.05 * g.kop, 0, 0) end -- prawa łapka: ujemne to zamach do tyłu
		if g.siad and g.siad > 0 then return CF(0, 0.02 * k * g.siad, -0.26 * k * g.siad) * KAT(1.30 * g.siad, 0, 0.22 * z * g.siad) end -- siedzi: łapki przed sobą, podeszwy do patrzącego
	end
	return nil
end

---------------------------------------------------------------- dama (bohaterka filmu): osiem ramion ustawianych pozami
-- Ramię jest sztywne (rękaw, mankiet), rękawica rusza się w nadgarstku. Poza ramienia: { korzeń (kostki, układ modelu), dokąd biegnie, dokąd patrzą palce, dokąd patrzy wierzch dłoni }; lewa strona, prawa to odbicie.
-- gest.pozy = { nazwa = waga }: ile której pozy (reszta do 1 to SPOCZ, na której dama stoi: pary 3 i 4 są nogami). Miejsca w SPOCZ są takie jak w modele/kostki_bohaterowie.py (ramie()).
local VOX = 0.095 -- bok kostki modelu
local SPOCZ = {
	{ V3(-4, 19.4, 0), V3(-8, 3, -3.6), V3(-0.25, 1, -0.1), V3(0, 0.1, -1) },
	{ V3(-4, 17.4, 0.6), V3(-10.2, -1.2, -3), V3(-1, 0.35, -0.15), V3(0, 0.1, -1) },
	{ V3(-7, 9.4, -2), V3(-6.4, -2.5, -4.4), V3(-0.12, -0.85, -0.42), V3(0, 0.5, -1) },
	{ V3(-7, 9.4, 6.4), V3(-7, -2.5, 2.6), V3(-0.42, -0.85, 0.2), V3(-0.6, 0.3, -1) },
}
local POZY = {
	wachlarz = { -- pawi ogon: osiem rękawic w półkolu za głową i kokardą, sercem do patrzącego
		{ V3(-3.8, 34, 2.6), V3(-0.31, 0.95, 0.02), V3(-0.24, 1, 0), V3(0, 0, -1) },
		{ V3(-7.2, 28.8, 2.4), V3(-0.74, 0.68, 0.02), V3(-0.70, 0.72, 0), V3(0, 0, -1) },
		{ V3(-8, 24, 2.2), V3(-0.97, 0.25, 0.02), V3(-0.98, 0.20, 0), V3(0, 0, -1) },
		{ V3(-7.4, 19.4, 2), V3(-0.95, -0.30, 0.02), V3(-0.94, -0.34, 0), V3(0, 0, -1) },
	},
	smiech = { -- „ohohoho”: prawa ręka wierzchem przy ustach (SMIECH_P), druga na biodrze, reszta szeroko
		{ V3(-4, 19.4, 0), V3(-9, 1.6, -1), V3(-0.5, 0.9, 0), V3(0, 0.1, -1) },
		{ V3(-4, 17.4, 0.6), V3(-8.4, -4.6, -2.4), V3(0.75, -0.55, -0.5), V3(-0.3, 0.6, -1) },
	},
	druty = { -- siedzi na sukni: osiem rękawic w kole wokół robótki, palcami (i drutami) do środka
		{ V3(-4, 19.4, -1), V3(-7.5, 1.1, -8), V3(0.82, -0.57, -0.1), V3(0, 0, -1) },
		{ V3(-4.6, 16.4, -1), V3(-9.3, -2, -8.5), V3(0.99, -0.14, -0.1), V3(0, 0, -1) },
		{ V3(-7, 9.4, -3), V3(-6, -1.4, -6.5), V3(0.95, 0.31, -0.1), V3(0, 0, -1) },
		{ V3(-7.4, 8.6, -2), V3(-4.4, -4.4, -7.5), V3(0.77, 0.64, -0.1), V3(0, 0, -1) },
	},
	garda = { -- rękawice skulone na sukni, zanim się rozłożą
		{ V3(-3, 16, 0), V3(1.6, -4.4, -9), V3(0.35, 1, -0.1), V3(-0.2, 0, -1) },
		{ V3(-4, 14, 0), V3(-1.8, -5, -9), V3(0.30, 1, -0.1), V3(-0.2, 0, -1) },
		{ V3(-6, 9, -2), V3(1.2, -4, -8), V3(0.28, 1, -0.1), V3(-0.2, 0, -1) },
		{ V3(-7, 8, -1), V3(-2.4, -5, -7), V3(0.25, 1, -0.1), V3(-0.2, 0, -1) },
	},
}
local SMIECH_P = { V3(-4, 19.4, 0), V3(-4.6, -0.6, -8.6), V3(0.52, 0.84, 0.05), V3(-0.15, 0.10, -1) }
local LUSTRO, ZERO_0 = V3(-1, 1, 1), V3(0, 0, 0)
local function osie(palce, wierzch) -- obrót, w którym Y to palce, a −Z wierzch dłoni
	local x = palce:Cross(-wierzch).Unit
	return CFrame.fromMatrix(V3(0, 0, 0), x, palce, x:Cross(palce))
end
local OSIE_1 = {} -- [z][nr] = odwrotność obrotu, w którym rękawica jest zrobiona w modelu
for _, z in { -1, 1 } do
	OSIE_1[z] = {}
	for i, q in SPOCZ do
		local m = if z < 0 then V3(1, 1, 1) else LUSTRO
		OSIE_1[z][i] = osie((q[3] * m).Unit, (q[4] * m).Unit):Inverse()
	end
end
for _, w in { SPOCZ, POZY.wachlarz, POZY.smiech, POZY.druty, POZY.garda, { SMIECH_P } } do
	for _, q in w do for j = 2, 4 do q[j] = q[j].Unit end end
end
local obrot = {} -- [rękawica] = jej obrót względem ramienia, policzony razem z ramieniem chwilę wcześniej
local function ramie(c, t, bieg, s, k)
	local g, z, nr = s.gest, c.z, tonumber(c.nr)
	local q = SPOCZ[nr]
	local B, D, G, P, suma = q[1], q[2], q[3], q[4], 0
	if g and g.pozy then
		local b, d, pa, wi = V3(0, 0, 0), V3(0, 0, 0), V3(0, 0, 0), V3(0, 0, 0)
		for n, waga in g.pozy do
			if waga > 0.001 then
				local u = if n == "smiech" and nr == 1 and z > 0 then SMIECH_P else POZY[n][nr] or q
				b, d, pa, wi, suma = b + u[1] * waga, d + u[2] * waga, pa + u[3] * waga, wi + u[4] * waga, suma + waga
			end
		end
		if suma > 0 then
			local r = max(0, 1 - suma)
			B, D, G, P = (B * r + b) / (r + suma), (D * r + d).Unit, (G * r + pa).Unit, (P * r + wi).Unit
		end
	end
	local stoi = if nr > 2 then max(0, 1 - suma) else 0 -- ile jest nogą
	local f = t * 1.25 + nr * 1.9 + z
	local luz = 1 - stoi
	D += V3(0, 0.05 * sin(f), 0.05 * sin(0.8 * f + 1)) * luz
	G += V3(0.10 * sin(1.3 * f), 0, 0.08 * sin(1.1 * f + 2)) * luz
	if g and g.pozy and g.pozy.wachlarz then D += V3(0.05 * sin(t * 5 - nr), 0.05 * cos(t * 5 - nr), 0) * g.pozy.wachlarz end -- wachlarz faluje
	if stoi > 0 and bieg > 0.01 then -- chodzi na czterech rękach: na przemian lewa przednia z prawą tylną
		local a = TAU * (s.faza or t * 2.3 / sqrt(max(k, 0.3))) + (if nr == 3 then 0 else pi) + (if z > 0 then pi else 0)
		B += V3(0, 1.8 * max(0, sin(a)) * bieg * stoi, 0)
		D += V3(0, 0, 0.38 * cos(a) * bieg * stoi)
	end
	if g and g.druty and g.druty > 0 then -- druty chodzą na zmianę, dziesięć stuknięć na sekundę
		local a = TAU * 5 * t + nr * 1.7 + (if z > 0 then pi else 0)
		B += V3(0.45 * sin(a), 0.70 * cos(a), 0) * g.druty
		G += V3(0.12 * cos(a), 0, 0) * g.druty
	end
	if g and g.lap then -- łapie coś ośmioma rękami, jedna po drugiej: szybkie wyciągnięcie i powrót
		local u = udzial(0, 0.24, g.lap - 0.085 * (2 * nr - (if z < 0 then 2 else 1)))
		B += D * (4 * sin(pi * u))
	end
	local m = if z < 0 then V3(1, 1, 1) else LUSTRO
	local R = CFrame.fromRotationBetweenVectors(q[2] * m, D.Unit * m)
	G = G.Unit
	obrot[c.nr .. z] = R:Inverse() * osie(G * m, (P - G * P:Dot(G)).Unit * m) * OSIE_1[z][nr]
	return CF((B - q[1]) * m * (VOX * k)) * R
end
function RUCH.dama(c, t, bieg, radosc, v, s, k)
	local typ, n, g = c.typ, c.n, s.gest
	if typ == "Reka" then
		return ramie(c, t, bieg, s, k)
	elseif typ == "Dlon" then
		return obrot[c.nr .. c.z]
	elseif typ == "Oczy" then
		local smiech = if g and g.smiech then g.smiech > 0.5 else radosc > 0.4
		local widac
		if n == "OczySmiech" then widac = smiech
		elseif n == "OczyUsta" then widac = g ~= nil and (g.usta or 0) > 0.35
		elseif n == "Oczy" then widac = not smiech and not (g and g.zamkn)
		else widac = not (g and g.oczka and tonumber(c.nr) > g.oczka) end
		return if widac then nil else CF(0, 0, 0.42 * k) -- to, czego nie widać, stoi w głębi głowy
	elseif typ == "Ucho" and g and g.smiech then -- przy śmiechu kokarda się trzęsie
		return KAT(0.05 * sin(t * 2.4), 0, -c.z * (0.05 * sin(t * 1.7 + c.z) + 0.09 * sin(t * 19) * g.smiech))
	end
	return nil
end

---------------------------------------------------------------- jedynka (bohater filmu): goryl-bramkarz, ręce ustawia się od celu dla rękawicy
-- Poza lewej ręki (prawa to odbicie), w kostkach, układ modelu: { nadgarstek, dokąd wypycha łokieć, dokąd pokazują palce, dokąd patrzy wnętrze dłoni, zgięcie palców, wskazującego, kciuka (radiany) }.
-- Bark i łokieć liczą się same. gest.rece = { nazwa = waga }: obie ręce, gest.lewa i gest.prawa: tylko jedna (zamiast rece); reszta do 1 to gotowy, w której stoi. Liczby w gotowy i LOKIEC są takie jak GOTOWY w modele/kostki_bohaterowie.py.
local VOX_1 = 0.1 -- bok kostki modelu
local BARK, LOKIEC = V3(-13.4, 22.6, 0.5), V3(-17.6, 13.4, 3)
local LAPY = {
	gotowy = { V3(-16, 11.6, -6.6), LOKIEC - BARK, V3(-0.12, -0.66, -0.74), V3(0.12, 0.8, -1), 0, 0, 0 },
	stop = { V3(-17.4, 18.4, -7), V3(-0.5, -1, 0.4), V3(-0.16, 1, -0.05), V3(0.1, 0, -1), 0, 0, 0 }, -- rękawice przy głowie, wnętrzem do patrzącego
	gora = { V3(-17, 38, -2), V3(-1, -0.2, 0.3), V3(-0.12, 1, 0.05), V3(0.2, 0, -1), 0, 0, 0 }, -- obie w górze
	lapie = { V3(-11.5, 13.5, -15), V3(-1, -0.5, 0.2), V3(0.25, 0.45, -1), V3(1, 0.25, -0.1), 0.35, 0.35, 0.3 }, -- coś okrągłego między rękawicami, przed brzuchem
	klask = { V3(-3.4, 14, -15.5), V3(-1, -0.6, 0.2), V3(0, 0.75, -0.7), V3(1, 0, 0), 0, 0, -0.3 }, -- klaśnięcie: wnętrza prawie się stykają
	bije = { V3(-6.2, 14.6, -13.6), V3(-1, -0.1, -0.1), V3(0.94, 0.3, 0.1), V3(0.05, 0, 1), 1.5, 1.5, 1.1 }, -- pięść na piersi
	zamach = { V3(-13, 17.5, -14.5), V3(-1, 0.1, 0), V3(0.7, 0.5, -0.5), V3(0.4, 0, 1), 1.5, 1.5, 1.1 }, -- pięść odwiedziona od piersi
	jeden = { V3(-16.5, 27, -8), V3(-0.8, -1, 0.2), V3(-0.06, 1, -0.04), V3(0.15, 0, -1), 2.3, 0, 1.2 }, -- jeden palec w górę
	szczypie = { V3(-9, 14.5, -17.5), V3(-1, -0.7, 0), V3(0.62, 0.78, 0), V3(0.75, -0.55, 0.2), 1.5, 0.55, 0.75 }, -- palec i kciuk trzymają coś małego przed nosem
	oczy = { V3(-10.5, 23.5, -15.5), V3(-1, -0.6, 0), V3(0.32, 0.92, 0.18), V3(0.2, 0, 1), 1.45, 1.45, 0.9 }, -- pięść przy oku: ociera łzy
	biodro = { V3(-15.5, 9.5, -2.5), V3(-1, 0.1, 0.4), V3(0.75, -0.3, -0.5), V3(0.3, 0.1, 1), 1.3, 1.3, 0.8 }, -- pod bokiem
}
local REKA_1, REKA_2 = (LOKIEC - BARK).Magnitude, (LAPY.gotowy[1] - LOKIEC).Magnitude
local function uklad(y, x) -- obrót, w którym Y to y, a X leży jak najbliżej x
	y = y.Unit
	x = (x - y * x:Dot(y)).Unit
	return CFrame.fromMatrix(ZERO_0, x, y, x:Cross(y))
end
local PLASZCZ = (LOKIEC - BARK):Cross(LAPY.gotowy[1] - BARK) -- normalna płaszczyzny ręki w modelu
local RAMIE_1, PRZED_1 = uklad(LOKIEC - BARK, PLASZCZ):Inverse(), uklad(LAPY.gotowy[1] - LOKIEC, PLASZCZ):Inverse()
local DLON_1 = uklad(LAPY.gotowy[3], LAPY.gotowy[4]):Inverse()
local OS_G = LAPY.gotowy[3].Unit
local OS_ZG = OS_G:Cross((LAPY.gotowy[4] - OS_G * LAPY.gotowy[4]:Dot(OS_G)).Unit) -- wokół niej zginają się palce, do wnętrza dłoni; kciuk wokół OS_G
local function odbicie(c) -- to samo po prawej stronie
	local x, y, z, a, b, d, e, f, g, h, i, j = c:GetComponents()
	return CF(-x, y, z, a, -b, -d, -e, f, g, -h, i, j)
end
local kosciRak = { [-1] = {}, [1] = {} } -- przedramię, rękawica i palce, policzone razem z rękawem chwilę wcześniej
local function rekaG(c, t, bieg, radosc, s, k)
	local g, z = s.gest, c.z
	local pozy = if not g then nil else (if z < 0 then g.lewa else g.prawa) or g.rece
	local W, E, G, D, a1, a2, a3, suma = ZERO_0, ZERO_0, ZERO_0, ZERO_0, 0, 0, 0, 0
	local function dodaj(q, w)
		if w < 0.001 then return end
		W, E, G, D, suma = W + q[1] * w, E + q[2].Unit * w, G + q[3].Unit * w, D + q[4].Unit * w, suma + w
		a1, a2, a3 = a1 + q[5] * w, a2 + q[6] * w, a3 + q[7] * w
	end
	if pozy then for n, w in pozy do dodaj(LAPY[n], w) end end
	if not (g and g.rece or pozy) then
		dodaj(LAPY.gora, 0.9 * radosc)
		local u = (t * 0.11 + 0.3) % 1 * 9 -- co dziewięć sekund klaszcze w rękawice, dwa razy
		if u < 0.9 then dodaj(LAPY.klask, (1 - bieg) * (1 - radosc) * gladko(0, 0.16, u) * (1 - gladko(0.62, 0.9, u)) * (1 - 0.40 * sin(pi * udzial(0.20, 0.46, u)))) end
	end
	local stoi = max(0, 1 - suma)
	dodaj(LAPY.gotowy, stoi)
	W, a1, a2, a3 = W / suma, a1 / suma, a2 / suma, a3 / suma
	local f = t * 2.4
	W += V3(0.35 * sin(0.7 * f + z), 0.55 * sin(f + 0.5 * z), 0.4 * sin(0.5 * f)) * (0.35 + 0.65 * stoi) -- czeka na strzał: rękawice chodzą w rytm oddechu, a palce przebierają
	a1 += 0.12 * (1 + sin(1.3 * f + z)) * stoi
	a2 += 0.12 * (1 + sin(1.3 * f + z + 0.8)) * stoi
	if bieg > 0.01 then
		local a = TAU * (s.faza or t * 2.3 / sqrt(max(k, 0.3)))
		W += V3(0, -1.5 + 1.2 * abs(sin(a)), 6.5 * sin(a) * z) * (bieg * stoi)
	end
	if radosc > 0.01 and suma > stoi then W += V3(1.6 * sin(t * 19), 1.2 * abs(cos(t * 9.5)), 0) * min(1, radosc) * (1 - stoi) end -- macha
	local B = if g and g.bark then BARK + V3(0, g.bark, 0) else BARK -- wzruszenie ramion (kostki)
	local d = W - B
	local r = clamp(d.Magnitude, abs(REKA_1 - REKA_2) + 0.5, REKA_1 + REKA_2 - 0.05)
	local n = d.Unit
	local a = (REKA_1 * REKA_1 - REKA_2 * REKA_2 + r * r) / (2 * r)
	local p = (E - n * E:Dot(n)).Unit
	local L_ = B + n * a + p * sqrt(max(0, REKA_1 * REKA_1 - a * a))
	W = B + n * r
	local N = p:Cross(n) -- ta sama normalna co PLASZCZ
	local R1, R2 = uklad(L_ - B, N) * RAMIE_1, uklad(W - L_, N) * PRZED_1
	local R3 = uklad(G, D) * DLON_1
	local w = kosciRak[z]
	w.Prze, w.Dlon, w.Palc, w.Pale, w.Kciu = R1:Inverse() * R2, R2:Inverse() * R3, OS(OS_ZG, a1), OS(OS_ZG, a2), OS(OS_G, a3) * OS(OS_ZG, 0.5 * a3)
	local o = CF((B - BARK) * (VOX_1 * k)) * R1
	if z > 0 then
		for i, q in w do w[i] = odbicie(q) end
		return odbicie(o)
	end
	return o
end
local MINY_1 = { [0] = "Oczy", "OczySzok", "OczySmiech", "OczyBoj", "Oczy" } -- gest.mina
local function zerka(t, n, ile) -- spojrzenie, które co jakiś czas przeskakuje gdzie indziej; → −ile…ile
	local x = t * 0.55
	local i, u = floor(x), min(1, (x % 1) * 12)
	return ((los(i - 1, n) - 0.5) * (1 - u) + (los(i, n) - 0.5) * u) * 2 * ile
end
function RUCH.jedynka(c, t, bieg, radosc, v, s, k)
	local typ, n, z, g = c.typ, c.n, c.z, s.gest
	if typ == "Reka" then return rekaG(c, t, bieg, radosc, s, k) end
	local mina = if g and g.mina then g.mina elseif radosc > 0.4 then 2 else 0
	local kos = kosciRak[z][typ]
	if kos then
		return kos
	elseif typ == "Oczy" then
		local zren = string.sub(n, 1, 8) == "OczyZren"
		local widac = if n == "OczyLzy" then mina == 4 elseif zren then MINY_1[mina] == "Oczy" else MINY_1[mina] == n
		if not widac then return CF(0, 0, 0.8 * k) end -- stoi w głębi głowy
		if not zren then return nil end
		local o = if g and g.oko then g.oko else V3(zerka(t, 3, 0.55), zerka(t, 7, 0.25), 0) -- gest.oko: źrenice w kostkach, x w prawo modelu
		return CF((o.X - z * (g and g.zez or 0)) * VOX_1 * k, o.Y * VOX_1 * k, 0)
	elseif typ == "Brew" then
		local kat, y = 0.03 * sin(t * 0.9), 0.15 * sin(t * 0.7) -- kat: zewnętrzny koniec w dół
		if mina == 1 then kat, y = 0.05, 2.0 elseif mina == 2 then kat, y = 0.10, 0.8 elseif mina == 3 then kat, y = -0.46, -0.7 elseif mina == 4 then kat, y = 0.26, 0.9 end
		if g and g.brwi then y += g.brwi end
		return CF(0, y * VOX_1 * k, 0) * KAT(0, 0, -z * kat)
	elseif typ == "Szcz" then
		return KAT(-0.42 * (if g and g.szczeka then g.szczeka else 0.55 * radosc * (0.7 + 0.3 * sin(t * 17))), 0, 0)
	elseif typ == "Noga" and g and g.rozkrok then
		return CF(z * 2.2 * g.rozkrok * VOX_1 * k, 0, 0) * KAT(0, -0.35 * z * g.rozkrok, 0)
	end
	return nil
end

---------------------------------------------------------------- dziewiatka (bohater filmu): lis, który udaje, że nic go nie rusza, i dziewięć ogonów, które mówią prawdę
local VOX_9, OGON_KAT = 0.09, rad(20.5) -- bok kostki modelu, kąt między ogonami
local BOK_9 = {}
for i = 1, 9 do BOK_9[i] = V3(cos((i - 5) * OGON_KAT), -sin((i - 5) * OGON_KAT), 0) end -- wokół tej osi ogon kładzie się do tyłu albo do przodu
function RUCH.dziewiatka(c, t, bieg, radosc, v, s, k)
	local typ, n, z, g = c.typ, c.n, c.z, s.gest
	if typ == "Ogon" then
		if n == "OgonKorona" then -- wisi nad głową, w skoku zostaje w tyle
			return CF(0, (0.45 * sin(t * 1.9) - 1.3 * v + (g and g.korona or 0)) * VOX_9 * k, 0) * KAT(0.05 * sin(t * 1.3), 0.22 * sin(t * 0.8), 0.05 * sin(t * 1.7 + 1) + (g and g.krzywo or 0))
		end
		local nr = tonumber(c.nr) :: number
		local kat = (nr - 5) * OGON_KAT
		local konc = string.sub(n, 5, 5) == "B"
		local wach = if g and g.wachlarz then g.wachlarz else 1 - 0.62 * bieg -- 1: rozłożone, 0: złożone w jeden
		local merda = max(radosc, g and g.merda or 0)
		local wlasny = 1 + 0.25 * (los(nr, 1) - 0.5) -- każdy ma swoje tempo
		local f, m = t * 1.5 * wlasny - 0.75 * nr, t * 15 * wlasny + 2.1 * nr
		if konc then -- koniec spóźnia się za nasadą
			return KAT(0, 0, 0.13 * sin(f - 1.1) + 0.34 * merda * sin(m - 1.0)) * OS(BOK_9[nr], 0.10 * sin(1.3 * f - 1.4) + 0.30 * bieg - 0.35 * v * bieg)
		end
		local zloz = max(1 - wach, if nr > 5 and g and g.polowa then g.polowa else 0)
		local pod = if g and g.podbij and g.podbij[nr] then 0.34 * g.podbij[nr] * (if nr < 5 then -1 else 1) else 0
		return KAT(0, 0, kat * zloz + pod + 0.055 * sin(f) + 0.17 * merda * sin(m)) * OS(BOK_9[nr], 0.05 * sin(1.3 * f) + 0.62 * bieg + 0.04 * (nr % 3) * zloz)
	elseif typ == "Oczy" then
		local mina = g and g.mina or 0 -- 0 zwykła, 1 wzruszony (wielkie oczy), 2 zawstydzony (rumieniec, źrenice w bok)
		local widac = if n == "OczyDuze" then mina == 1 elseif n == "OczyRumien" then mina == 2 else mina ~= 1
		if not widac then return CF(0, 0, 0.45 * k) end
		if n ~= "OczyZren" then return nil end
		local o = if g and g.oko then g.oko elseif mina == 2 then V3(1.25, -0.15, 0) else V3(zerka(t, 5, 0.9), 0, 0)
		return CF(o.X * VOX_9 * k, o.Y * VOX_9 * k, 0)
	elseif typ == "Reka" then
		local q = if not g then nil elseif z < 0 then g.lewa else g.prawa -- { ile tej pozy, do przodu, w bok, skręt (radiany) }
		local f = TAU * (s.faza or t * 2.3 / sqrt(max(k, 0.3)))
		local x, w = 0.5 * sin(f) * z * -bieg + 0.03 * sin(t * 2.4), 0.03 * sin(t * 2.4 + z) + 0.12 * bieg
		if q then return KAT(x + (q[2] - x) * q[1], z * q[4] * q[1], z * (w + (q[3] - w) * q[1])) end
		return KAT(x, 0, z * w)
	elseif typ == "Noga" and g and (g.kop and z > 0 or g.rozkrok) then
		return KAT(if g.kop and z > 0 then 1.05 * g.kop else 0, 0, 0.5 * z * (g.rozkrok or 0)) -- prawa noga: ujemne to zamach do tyłu
	end
	return nil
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

local function lezy(cf, a, b, c) return a * abs(cf.RightVector.Y) + b * abs(cf.UpVector.Y) + c * abs(cf.LookVector.Y) end -- jak wysoko jest środek obróconej kostki (a, b, c: połowy boków), która dotyka ziemi: tocząc się, podskakuje na rogach

---------------- dwojka: wszędzie turla przed sobą piłkę, a wokół niego sypie śnieg. Popis: tup, tup, tup, „pof”, piłka toczy się na pół studa, siada z wrażenia, a z piłki wyskakuje złote ×2
local SNIEG, ZLOTE_X, PILKA_B, PILKA_C = RGB(246, 250, 255), N(255, 206, 40), RGB(250, 250, 255), RGB(34, 30, 52)
local POF, RAZY2, PISK = 1.10, 2.05, 2.50
local CYFRY = { -- „×2” z siedmiu belek: { x, y, szerokość, wysokość, obrót }, w wysokościach napisu
	{ -0.52, -0.06, 0.62, 0.17, pi / 4 }, { -0.52, -0.06, 0.62, 0.17, -pi / 4 },
	{ 0.28, 0.42, 0.56, 0.17, 0 }, { 0.48, 0.21, 0.17, 0.36, 0 }, { 0.28, 0, 0.56, 0.17, 0 }, { 0.08, -0.21, 0.17, 0.36, 0 }, { 0.28, -0.42, 0.56, 0.17, 0 },
}
ZYCIE.dwojka = { czas = 4.6, chwile = { { 0.32, "tup" }, { 0.57, "tup" }, { 0.82, "tup" }, { POF, "pof" }, { RAZY2, "ping" }, { PISK, "pisk" } } }
function ZYCIE.dwojka.ruch(e, p, g, t)
	local k, x, G = p.z.k, e.x, e.gest
	G.mina, G.dziob, G.skrz, G.siad, G.kop, G.wiatr = nil, nil, nil, nil, nil, nil
	if not x then
		p.poza, p.wisi = nil, 0
		return
	end
	local idzie = udzial(0.08, 0.83, x) * 3 -- trzy kroczki do piłki, na końcu wraca
	local przod = 0.42 * k * (gladko(0.08, 0.83, x) - gladko(3.75, 4.5, x))
	local kroki = if x < 0.83 then abs(sin(pi * idzie)) else 0
	G.kop = if x < 0.86 then nil elseif x < POF then -0.75 * gladko(0.86, 1.02, x) + 1.75 * gladko(1.03, POF, x) else 1 - gladko(POF + 0.05, POF + 0.22, x)
	if G.kop == 0 then G.kop = nil end
	local siad = gladko(1.32, 1.50, x) * (1 - gladko(PISK - 0.05, PISK + 0.08, x))
	G.siad = if siad > 0 then siad else nil
	G.mina = if x > POF + 0.08 and x < PISK - 0.10 then 1 elseif x >= PISK - 0.10 and x < 4.1 then 2 else 0
	G.dziob = if x > POF + 0.08 and x < PISK - 0.10 then 1 else 0.9 * sin(pi * udzial(PISK, PISK + 0.35, x))
	local a, b = udzial(PISK, PISK + 0.44, x), udzial(PISK + 0.44, PISK + 0.80, x) -- dwa podskoki z radości
	local h = (0.55 * 4 * a * (1 - a) + 0.32 * 4 * b * (1 - b)) * k + 0.10 * k * sin(pi * udzial(1.50, 1.66, x))
	G.skrz = max(0.55 * gladko(1.2, 1.35, x) * (1 - gladko(1.6, 1.9, x)), gladko(PISK - 0.05, PISK + 0.1, x) * (1 - gladko(PISK + 0.7, PISK + 1.0, x)))
	G.wiatr = 0.6 * sin(pi * udzial(PISK, PISK + 0.9, x))
	p.wisi = h
	p.poza = CF(0, h + 0.05 * k * kroki - 0.155 * k * siad, -przod) * KAT(0.10 * siad, 0, if x < 0.83 then 0.13 * sin(pi * idzie) * (if floor(idzie) % 2 == 0 then 1 else -1) else 0)
	patrza(g, p, 12)
	if a > 0 and a < 1 then
		for _, q in g.p do if q ~= p and odleglosc(p, q) < 10 then q.hop = max(q.hop, 4 * a * (1 - a) * 0.35 * sqrt(q.z.k)) end end
	end
end
function ZYCIE.dwojka.kostki(e, p, g, t, K)
	local k, x, w, m = p.z.k, e.x, e.w, e.m
	local dt = clamp(t - (w.t or t), 0, 0.2)
	w.t = t
	local ck, sk = cos(p.kat), sin(p.kat)
	local R = 0.24 * k -- pół piłki
	local bok = 0.36 * k -- piłka leży przed prawą łapką, więc nie zasłania mu brzuszka ani szalika
	local d = if x then nil else 0.92 + (if p.bieg > 0.3 then 0.42 * abs(sin(pi * p.faza)) else 0) -- w marszu piłka odskakuje przed każdym krokiem
	local bx, bz = w.bx or p.x - 0.92 * k * sk + bok * ck, w.bz or p.y - 0.92 * k * ck - bok * sk
	if d then
		w.x0, w.z0 = nil, nil
		local cx, cz = wPlocie(g, p.x - d * k * sk + bok * ck, p.y - d * k * ck - bok * sk, R)
		local daleko = sqrt((bx - p.x) ^ 2 + (bz - p.y) ^ 2) > 2.6 * k
		if p.bieg > 0.3 or daleko then
			local u = 1 - exp(-(if daleko then 3 else 9) * dt)
			bx, bz = bx + (cx - bx) * u, bz + (cz - bz) * u
		end
	else -- popis: najpierw piłka podjeżdża pod łapki, potem „pof”
		if not w.x0 then w.x0, w.z0 = bx, bz end
		local od = gladko(0, 0.7, x)
		local dal = (1.26 + 0.55 * (1 - (1 - udzial(POF, POF + 0.75, x)) ^ 2.4)) * k
		local cx, cz = wPlocie(g, p.x - dal * sk + bok * ck, p.y - dal * ck - bok * sk, R)
		bx, bz = w.x0 + (cx - w.x0) * od, w.z0 + (cz - w.z0) * od
	end
	local rx, rz = bx - (w.bx or bx), bz - (w.bz or bz)
	local droga = sqrt(rx * rx + rz * rz)
	w.obr = w.obr or CFrame.identity
	if droga > 1e-3 then w.obr = OS(V3(rz, 0, -rx) / droga, min(droga / R, 1.2)) * w.obr end -- toczy się, a nie ślizga
	w.bx, w.bz = bx, bz
	local pil = CF(bx, max(R, lezy(w.obr, 0.85, 0.85, 0.85) * R), bz) * w.obr
	daj(e, 1, pil, 1.7 * R, 1.7 * R, 1.7 * R, PILKA_B, false)
	daj(e, 2, pil, 1.86 * R, 0.62 * R, 0.62 * R, PILKA_C, false)
	daj(e, 3, pil, 0.62 * R, 1.86 * R, 0.62 * R, PILKA_C, false)
	daj(e, 4, pil, 0.62 * R, 0.62 * R, 1.86 * R, PILKA_C, false)
	if not x then -- płatki śniegu, tylko nad nim
		for i = 1, 5 do
			local f = t * 0.30 + i / 5
			local u, nr = f % 1, floor(f)
			local a, r = los(i, nr) * TAU, p.r * (0.5 + 0.8 * los(nr, i))
			local b = (0.075 + 0.04 * los(i, 4)) * min(1, u / 0.1) * min(1, (1 - u) / 0.15) * m
			daj(e, 4 + i, CF(p.x + r * sin(a) + 0.12 * sin(t * 2 + i), max(2.5 * k * (1 - u), 0.06), p.y + r * cos(a)) * KAT(t + i, 2 * t, 0), b, b, b, SNIEG, false)
		end
		return
	end
	local u = x - POF
	if u > 0 and u < 0.45 then -- „pof”: trzy kłębki śniegu
		for i = 1, 3 do
			local a = p.kat + (i - 2) * 1.0
			local r, b = (1.05 + 0.55 * u / 0.45) * k, 0.26 * k * sin(pi * min(1, u / 0.45 + 0.12))
			daj(e, 4 + i, CF(p.x - r * sin(a), 0.14 * k + 0.5 * k * u, p.y - r * cos(a)) * KAT(3 * u, i, 0), b, b, b, SNIEG, false)
		end
	end
	local s = sprezyscie(udzial(RAZY2, RAZY2 + 0.30, x)) * (1 - gladko(3.70, 3.95, x))
	if s > 0.02 then -- „×2” wyskakuje z piłki na bok, przodem do patrzącego
		local lot = gladko(RAZY2, RAZY2 + 0.32, x)
		local H = 1.25 * k * s
		local cel = V3(p.x, 0, p.y) + K * V3(1.75 * k, 0, 0) * V3(1, 0, 1)
		local cx, cz = wPlocie(g, cel.X, cel.Z, 0.3 * k)
		local q = V3(bx, R + 0.6 * H, bz):Lerp(V3(cx, 1.05 * k + 0.06 * k * sin(t * 5), cz), lot)
		for i, b in CYFRY do daj(e, 7 + i, CF(q) * K * KAT(0, 0.25 * sin(t * 4), 0) * CF(b[1] * H, b[2] * H, 0) * KAT(0, 0, b[5]), b[3] * H, b[4] * H, 0.17 * H, ZLOTE_X, true) end
	end
end

---------------- dama: ciągnie za sobą kłębek różowej włóczki. Popis: siada na sukni, osiem rękawic robi na drutach czerwony szalik, a potem śmieje się „ohohoho” z wierzchem rękawicy przy ustach
local WLOCZKA, WLOCZKA_J, WLOCZKA_C, DRUT = RGB(255, 79, 163), RGB(255, 156, 203), RGB(219, 44, 132), N(255, 214, 96)
local SZALIK = { RGB(224, 44, 64), RGB(248, 188, 68) }
local MOTEK_2, MOTEK_3 = KAT(0.5, 0.6, 0), KAT(-0.6, 0.3, 0.8) -- jak leżą dwie pozostałe warstwy nitki na kłębku
local DZIERGA, HOHO = 0.95, 4.10
local SYLABY = { 0, 0.33, 0.53, 0.73 } -- „oh-ho-ho-ho”
Sekrety.SYLABY = SYLABY -- scena w kapsule śmieje się tak samo
function Sekrety.hoho(u) -- u: sekundy od początku śmiechu → jak bardzo otwarte są usta (0–1)
	local a = 0
	for i, s in SYLABY do a = max(a, sin(pi * udzial(s, s + (if i == 1 then 0.27 else 0.17), u))) end
	return a
end
ZYCIE.dama = { czas = 6.4, chwile = { { DZIERGA, "druty" }, { DZIERGA + 0.9, "druty" }, { DZIERGA + 1.8, "druty" }, { HOHO, "hoho" } } }
function ZYCIE.dama.ruch(e, p, g, t)
	local k, x, G = p.z.k, e.x, e.gest
	G.pozy, G.druty, G.smiech, G.usta = nil, nil, nil, nil
	if not x then
		p.poza, p.wisi = nil, 0
		return
	end
	local siedzi = gladko(0.10, 0.75, x) * (1 - gladko(5.45, 6.1, x))
	local dzierga = gladko(0.25, 0.90, x) * (1 - gladko(3.65, 4.0, x))
	local smiech = gladko(3.70, 4.05, x) * (1 - gladko(5.25, 5.75, x))
	G.pozy = { druty = dzierga, smiech = smiech }
	G.druty = gladko(DZIERGA - 0.1, DZIERGA, x) * (1 - gladko(3.6, 3.7, x))
	local ha = Sekrety.hoho(x - HOHO)
	if x > HOHO - 0.05 and x < HOHO + 1.05 then G.smiech = 1 end
	G.usta = ha
	p.wisi = -0.275 * k * siedzi
	p.poza = CF(0, p.wisi + 0.05 * k * ha, 0) * KAT(0.09 * smiech + 0.05 * ha, 0, 0)
	if x > 3.6 then patrza(g, p, 16) end
	if ha > 0 then
		for _, q in g.p do if q ~= p and odleglosc(p, q) < 16 then q.hop = max(q.hop, 0.34 * ha * sqrt(q.z.k)) end end -- cała zagroda podskakuje w rytm śmiechu
	end
end
function ZYCIE.dama.kostki(e, p, g, t)
	local k, x, w, m = p.z.k, e.x, e.w, e.m
	local v = VOX * k -- kostka modelu
	local dt = clamp(t - (w.t or t), 0, 0.2)
	w.t = t
	local ck, sk = cos(p.kat), sin(p.kat)
	-- kłębek: toczy się za nią na nitce
	local R = 3.1 * v
	local cx, cz = wPlocie(g, p.x + (18 * sk + 9 * ck) * v, p.y + (18 * ck - 9 * sk) * v, R)
	local bx, bz = w.bx or cx, w.bz or cz
	local u = 1 - exp(-2.6 * dt)
	bx, bz = bx + (cx - bx) * u, bz + (cz - bz) * u
	local rx, rz = bx - (w.bx or bx), bz - (w.bz or bz)
	local droga = sqrt(rx * rx + rz * rz)
	w.obr = w.obr or CFrame.identity
	if droga > 1e-3 then w.obr = OS(V3(rz, 0, -rx) / droga, min(droga / R, 1.2)) * w.obr end
	if x and x > DZIERGA and x < 3.65 then w.obr = OS(V3(ck, 0, -sk), 7 * dt) * w.obr end -- przy dzierganiu się rozwija
	w.bx, w.bz = bx, bz
	local kl = CF(bx, max(1, lezy(w.obr, 0.86, 0.86, 0.86), lezy(w.obr * MOTEK_2, 0.95, 0.6, 0.6), lezy(w.obr * MOTEK_3, 0.6, 0.95, 0.6)) * R, bz) * w.obr
	daj(e, 1, kl, 1.72 * R, 1.72 * R, 1.72 * R, WLOCZKA, false)
	daj(e, 2, kl * MOTEK_2, 1.90 * R, 1.20 * R, 1.20 * R, WLOCZKA_J, false)
	if not x then
		daj(e, 3, kl * MOTEK_3, 1.20 * R, 1.90 * R, 1.20 * R, WLOCZKA_C, false)
		-- nitka: trzy odcinki od kłębka do sukni, w środku zwisa
		local a, b = V3(bx, 1.2 * R, bz), V3(p.x + 9 * sk * v, 6 * v, p.y + 9 * ck * v)
		local q = a
		for i = 1, 3 do
			local f = i / 3
			local n = a:Lerp(b, f) - V3(0, (if i < 3 then 1 else 0) * min(2.2 * v, 0.8 * R), 0)
			daj(e, 3 + i, CFrame.lookAt((q + n) / 2, n), 0.5 * v * m, 0.5 * v * m, (n - q).Magnitude + 0.2 * v, WLOCZKA_J, false)
			q = n
		end
		return
	end
	local M = CF(p.x, 0, p.y) * KAT(0, p.kat, 0) * (p.poza or CFrame.identity)
	-- druty: z każdej rękawicy do środka, na przemian w przód i w tył
	local s = gladko(0.80, DZIERGA, x) * (1 - gladko(3.62, 3.85, x))
	if s > 0.05 then
		for i = 1, 8 do
			local nr, z = (i + 1) // 2, if i % 2 == 1 then -1 else 1
			local kat = rad(({ 35, 8, -18, -40 })[nr])
			local a = TAU * 5 * t + nr * 1.7 + (if z > 0 then pi else 0)
			local d = 5.4 + 1.1 * sin(a)
			daj(e, 2 + i, M * CF(z * d * cos(kat) * v, (12.5 + d * sin(kat) + 0.5 * cos(a)) * v, (-13.4 - 0.25 * i) * v) * KAT(0, 0, z * kat), 8.5 * v * s, 0.62 * v, 0.62 * v, DRUT, true)
		end
	end
	-- szalik rośnie w dół, pas po pasie, i zostaje do końca śmiechu
	for i = 1, 4 do
		local r = sprezyscie(udzial(DZIERGA + 0.62 * (i - 1) + 0.1, DZIERGA + 0.62 * (i - 1) + 0.45, x)) * (1 - gladko(5.35 + 0.05 * i, 5.60 + 0.05 * i, x))
		local h = 2.4 * v
		daj(e, 10 + i, M * CF(0.25 * v * sin(t * 3 + i), 13.2 * v - (i - 0.5) * h, (-14.2 - 0.35 * i) * v) * KAT(0, 0, 0.05 * sin(t * 4 + i)), 5.2 * v * r, h * min(1, r) * 1.02, 1.1 * v, SZALIK[2 - i % 2], false)
	end
end

local function okno(a, b, c, d, x) return gladko(a, b, x) * (1 - gladko(c, d, x)) end -- wchodzi od a do b, schodzi od c do d
local function pilka4(e, i, cf, R) -- piłka z czterech kostek, taka jak u dwojki; i: pierwsza z nich; przy ziemi podskakuje na rogach
	cf += V3(0, max(0, max(0.94, lezy(cf, 0.85, 0.85, 0.85)) * R - cf.Position.Y), 0)
	daj(e, i, cf, 1.7 * R, 1.7 * R, 1.7 * R, PILKA_B, false)
	daj(e, i + 1, cf, 1.86 * R, 0.62 * R, 0.62 * R, PILKA_C, false)
	daj(e, i + 2, cf, 0.62 * R, 1.86 * R, 0.62 * R, PILKA_C, false)
	daj(e, i + 3, cf, 0.62 * R, 0.62 * R, 1.86 * R, PILKA_C, false)
end

---------------- jedynka: ziemia sypie mu się spod nóg, a z klaszczących rękawic leci kreda. Popis: piłka spada z nieba, łapie ją jedną ręką, nie patrząc, kręci nią na palcu i bębni w pierś tak, że podskakuje cała zagroda.
-- Za mocno: piłka pęka. Cisza, dwie fontanny łez, ociera oczy i znów stoi w bramce
do
	local LAP_1, KRECI_1, BUM_1, PYK_1, LZY_1, OCIERA_1 = 0.62, 1.45, { 2.50, 2.86, 3.22 }, 3.44, 4.05, 5.30
	local LZA, LZA_J, KREDA, FALA = N(96, 196, 255), N(214, 244, 255), RGB(250, 250, 255), N(255, 214, 90)
	local ZIEMIA_1 = { RGB(120, 92, 74), RGB(96, 176, 72), RGB(146, 112, 88) }
	local function lustroP(v) return V3(-v.X, v.Y, v.Z) end -- z lewej ręki na prawą
	local DO_PALCOW, OD_DLONI = lustroP(LAPY.gotowy[3].Unit), lustroP(LAPY.gotowy[4].Unit) -- w układzie prawej rękawicy
	ZYCIE.jedynka = { czas = 6.5, chwile = { { LAP_1, "lap" }, { KRECI_1, "kreci" }, { BUM_1[1], "bum" }, { BUM_1[2], "bum" }, { BUM_1[3], "bum" }, { PYK_1, "pyk" }, { LZY_1, "lzy" }, { OCIERA_1, "ociera" } } }
	function ZYCIE.jedynka.ruch(e, p, g, t)
		local k, x, G = p.z.k, e.x, e.gest
		if not x then
			if G.mina then table.clear(G) end -- znów stoi jak w bramce i klaszcze sam z siebie (RUCH)
			p.poza, p.wisi = nil, 0
			return
		end
		local bije, hop = 0, 0
		for _, s in BUM_1 do
			bije, hop = max(bije, okno(s - 0.08, s, s + 0.08, s + 0.22, x)), max(hop, sin(pi * udzial(s, s + 0.34, x)))
		end
		local widzi, bebni, smutny, placze, ociera = 1 - gladko(0.30, 0.50, x), okno(2.22, 2.40, 3.36, 3.60, x), okno(PYK_1 + 0.22, PYK_1 + 0.38, LZY_1, LZY_1 + 0.2, x), okno(LZY_1, LZY_1 + 0.18, OCIERA_1 + 0.1, OCIERA_1 + 0.3, x), okno(OCIERA_1, OCIERA_1 + 0.24, 6.05, 6.4, x)
		local kreci = okno(KRECI_1 - 0.1, KRECI_1 + 0.1, 2.25, 2.4, x)
		G.prawa = { stop = okno(0.16, LAP_1 - 0.12, 1.14, KRECI_1 - 0.02, x), jeden = 0.84 * okno(1.14, KRECI_1 - 0.02, LZY_1 - 0.05, LZY_1 + 0.25, x), oczy = ociera }
		G.lewa = { biodro = okno(0.30, 0.60, 2.16, 2.36, x), bije = bebni * bije, zamach = 0.85 * bebni * (1 - bije), oczy = ociera }
		G.mina = if x < 0.42 then 0 elseif x < 1.20 then 2 elseif x < 2.30 then 0 elseif x < PYK_1 then 3 elseif x < PYK_1 + 0.32 then 1 elseif x < LZY_1 then 0 elseif x < OCIERA_1 + 0.24 then 4 elseif x < 6.1 then 2 else 0
		G.oko = if G.mina == 0 then V3(0.9, 0.6, 0) * max(widzi, kreci, smutny) else nil
		G.brwi = 0.8 * widzi + 0.6 * kreci + 1.2 * smutny + 0.6 * placze
		G.szczeka = max(bebni * (0.45 + 0.55 * bije), 0.8 * okno(PYK_1, PYK_1 + 0.05, PYK_1 + 0.2, PYK_1 + 0.34, x), smutny * (0.14 + 0.12 * sin(46 * x)), placze * (0.85 + 0.15 * sin(17 * x)))
		G.rozkrok = 0.6 * bebni
		G.zgniot = max(if x > LAP_1 then 0.55 * exp(-9 * (x - LAP_1)) else 0, 0.35 * hop * bebni)
		G.glowa = KAT(0.20 * widzi + 0.06 * kreci - 0.10 * smutny + 0.13 * placze + 0.03 * placze * sin(11 * x), -0.16 * widzi + 0.45 * okno(0.36, 0.54, 1.0, 1.25, x) - 0.12 * max(kreci, smutny), -0.08 * kreci + 0.07 * smutny)
		p.wisi = 0.16 * k * sin(pi * udzial(PYK_1, PYK_1 + 0.26, x)) -- aż podskoczył
		p.poza = CF(0, p.wisi, 0) * KAT(0.05 * bebni * (1 - bije), 0, 0)
		if x > PYK_1 and x < PYK_1 + 1.2 then patrza(g, p, 18) end
		if hop > 0 then
			for _, q in g.p do if q ~= p and odleglosc(p, q) < 20 then q.hop = max(q.hop, 0.62 * hop * sqrt(q.z.k)) end end
		end
	end
	function ZYCIE.jedynka.kostki(e, p, g, t, K, cf)
		local k, x, w, inv = p.z.k, e.x, p.z.w, cf:Inverse()
		local ck, sk = cos(p.kat), sin(p.kat)
		local function wbok(a, b) return p.x + a * ck + b * sk, p.y - a * sk + b * ck end -- z układu zwierzaka (a w bok, b do tyłu) w układ zagrody
		if not x then
			if p.bieg > 0.3 then -- przy każdym kroku trzy grudki spod ciężkiej stopy
				local f = 2 * p.faza + 0.5
				local u, nr = f % 1, floor(f)
				for i = 1, 3 do
					local b = 0.20 * k * sin(pi * min(1, u + 0.12)) * (1 - 0.4 * los(i, nr))
					local a, c = wbok((if nr % 2 == 0 then 0.5 else -0.5) * k + (i - 2) * 0.45 * k * u, (0.25 + 0.4 * u) * k)
					a, c = wPlocie(g, a, c, b)
					daj(e, i, CF(a, 0.87 * b + 0.42 * k * 4 * u * (1 - u) * (0.6 + 0.4 * los(nr, i)), c) * KAT(5 * u + i, 3 * u, i), b, b, b, ZIEMIA_1[i], false)
				end
			end
			local u = ((t - (p.lag or 0) + p.z.ziarno) * 0.11 + 0.3) % 1 * 9 -- ta sama chwila co klaśnięcie w RUCH.jedynka
			for j, s in { 0.17, 0.46 } do
				local q = (u - s) / 0.42
				if q > 0 and q < 1 and p.bieg < 0.2 and p.stan ~= "radosc" then
					local sr = (inv * w.DlonL).Position:Lerp((inv * w.DlonP).Position, 0.5)
					for i = 1, 4 do
						local a = TAU * (i / 4 + 0.13 * j)
						local b = 0.15 * k * sin(pi * min(1, q + 0.15))
						daj(e, 3 + 4 * (j - 1) + i, CF(sr) * K * CF(cos(a) * (0.35 + 0.5 * q) * k, (sin(a) * (0.35 + 0.5 * q) + 0.2 * q) * k, 0) * KAT(2 * q, i, 0), b, b, b, KREDA, false)
					end
				end
			end
			return
		end
		local R = 0.38 * k
		local dlon = (inv * w.DlonP) * (DO_PALCOW * (0.36 * k) + OD_DLONI * (0.13 * k + R))
		local palec = (inv * w.PalecP) * (DO_PALCOW * (0.56 * k)) + V3(0, 0.96 * R, 0)
		if x < PYK_1 then
			local c, obr
			if x < LAP_1 then
				local u = x / LAP_1
				c, obr = dlon + V3(0.25 * k * (1 - u), 3.6 * k * (1 - u ^ 1.7), 0), KAT(5 * x, 0, 3 * x)
			else
				local u = udzial(1.14, KRECI_1, x)
				local drzy = 0
				for _, s in BUM_1 do drzy = max(drzy, sin(pi * udzial(s, s + 0.2, x))) end
				c, obr = dlon:Lerp(palec, gladko(0, 1, u)) + V3(0, 0.55 * k * 4 * u * (1 - u) + 0.14 * k * drzy, 0), KAT(0.35 + 0.1 * sin(9 * x), 15 * max(0, x - 1.14), 0.2)
			end
			pilka4(e, 1, CF(c) * obr, R * min(1, x / 0.10 + 0.2))
			if x < LAP_1 then -- smugi za spadającą
				for i = 1, 3 do daj(e, 4 + i, CF(c + V3((i - 2) * 0.55 * R, 1.9 * R + 0.3 * k * los(i, 2), 0)), 0.05 * k, 0.55 * k, 0.05 * k, KREDA, true) end
			elseif x < LAP_1 + 0.30 then -- plask
				local u = (x - LAP_1) / 0.30
				for i = 1, 8 do daj(e, 4 + i, CF(c) * K * KAT(0, 0, TAU * i / 8) * CF(0, R + (0.18 + 0.5 * u) * k, 0), 0.07 * k, 0.36 * k * (1 - u), 0.07 * k, if i % 2 == 0 then FALA else KREDA, true) end
			elseif x > KRECI_1 and x < BUM_1[1] - 0.1 then -- wiruje
				for i = 1, 4 do daj(e, 4 + i, CF(c + V3(0, (i % 2 - 0.5) * 0.7 * R, 0)) * KAT(0, 17 * x + TAU * i / 4, 0) * CF(0, 0, 1.28 * R), 0.42 * k, 0.05 * k, 0.05 * k, KREDA, true) end
			end
		else
			local u = (x - PYK_1) / 0.60
			if u < 1 then
				for i = 1, 14 do
					local a, q = TAU * los(i, 1), pi * (los(i, 2) - 0.42)
					local r, b = (0.45 + 1.15 * los(i, 3)) * k * (1 - (1 - u) ^ 2), 0.27 * k * (1 - u) * (0.6 + 0.6 * los(i, 4))
					daj(e, i, CF(palec + V3(cos(a) * cos(q) * r, sin(q) * r - 0.9 * k * u * u, sin(a) * cos(q) * r)) * KAT(6 * u + i, 4 * u, i), b, b, b, if i % 3 == 0 then PILKA_C else PILKA_B, false)
				end
			end
		end
		local b = 0
		for i, s in BUM_1 do if x >= s and x < s + 0.34 then b = i end end
		if b > 0 then -- fala po ziemi z ośmiu listew
			local u = (x - BUM_1[b]) / 0.34
			local r = (0.95 + 1.15 * u) * k
			for i = 1, 8 do
				local a = TAU * (i + 0.5 * (b % 2)) / 8
				local cx, cz = wPlocie(g, p.x + r * sin(a), p.y + r * cos(a), 0.2 * k)
				daj(e, 4 + i, CF(cx, 0.08 * k, cz) * KAT(0, a, 0), 0.74 * r * (1 - 0.45 * u), 0.14 * k, 0.24 * k * (1 - 0.8 * u), if i % 2 == 0 then FALA else KREDA, true)
			end
		end
		if x > LZY_1 then -- dwie fontanny: siedem kropli na oko
			local gl = inv * w.Glowa
			for i = 1, 14 do
				local s, f = if i % 2 == 0 then 1 else -1, 1.5 * (x - LZY_1) + i / 14
				local u = f % 1
				local start = x - u / 1.5 -- kiedy ta kropla wypłynęła
				if start < LZY_1 or start > OCIERA_1 + 0.05 then continue end
				local od = gl * (V3(0.62 * s, 0.70, -0.98) * k)
				local a, c = wbok(2.5 * s * k, -1.2 * k)
				a, c = wPlocie(g, a, c, 0.1 * k)
				local bok = 0.30 * k * (1 - 0.35 * u) * min(1, 0.45 + 4 * u)
				daj(e, i, CF(od.X + (a - od.X) * u, max(0.87 * bok, od.Y * (1 - u) + 1.05 * k * 4 * u * (1 - u)), od.Z + (c - od.Z) * u) * KAT(5 * u + i, 3 * u, i), bok, bok, bok, if i % 3 == 0 then LZA_J else LZA, true)
			end
		end
	end
end

---------------- dziewiatka: nudzi się, a ogony za jego plecami podbijają sobie piłkę. Popis: puf, rozdwaja się (pięć ogonów i cztery) i podaje sam sobie coraz szybciej, aż ten drugi puszcza mu piłkę między nogami.
-- Klik, znów jest jeden: korona siada krzywo, on patrzy w bok, a ogony biją brawo. Drugi lis to jedna siatka i osobna noga (Siatka.zlepek), zbudowane raz; w zagrodzie stoją ich klony, a popis czeka, aż wzór będzie gotowy
do
	local PUF_9, SIATKA_9, KLIK_9 = 0.55, 3.52, 5.00
	local PODAJE_9 = { 1.12, 1.55, 1.93, 2.26, 2.54, 2.78, 2.99, 3.18 } -- na zmianę: on, tamten, on…; przy ostatnim tamten zatrzymuje piłkę
	local BOK_9_, TEMPO_9 = 1.35, 0.66 -- jak daleko od środka staje każdy z nich (× k); co ile sekund ogony przerzucają piłkę
	local OBLOK, OBLOK_J, SMUGA_9 = N(190, 130, 255), N(232, 222, 255), N(255, 226, 150)
	local KIER_9 = {} -- w którą stronę rośnie ogon
	for i = 1, 9 do KIER_9[i] = V3(sin((i - 5) * OGON_KAT), cos((i - 5) * OGON_KAT), 0.23).Unit end
	local OGONY_9 = {}
	for i = 1, 9 do OGONY_9[i] = "OgonB" .. i end
	local lis9 = { wolne = {} } -- wzor: { cialo, noga, staw }
	local function przygotujLisa()
		if lis9.wzor then return end
		lis9.wzor = false
		local ok, w = pcall(function()
			local Siatka = require(script.Parent:WaitForChild("Siatka"))
			local d, staw = require(script.Parent:WaitForChild("Dane"):WaitForChild("dziewiatka")), nil
			for _, q in d.kosci do if q[1] == "NogaP1" then staw = V3(q[3], q[4], q[5]) end end
			local BEZ = { OgonKorona = true, OczyDuze = true, OczyRumien = true, NogaP1 = true }
			local cialo = Siatka.zlepek(d, function(n)
				if BEZ[n] or string.sub(n, 1, 4) == "Ogon" and tonumber(string.sub(n, -1)) < 6 then return nil end
				return if n == "RekaL" then KAT(0.25, 0, -0.55) elseif n == "RekaP" then KAT(0.25, 0, 0.55) else true
			end)
			return { cialo = cialo, noga = Siatka.zlepek(d, function(n) return n == "NogaP1" end, nil, staw), staw = staw }
		end)
		lis9.wzor = if ok then w else nil -- po błędzie spróbuje następny lis
	end
	local function schowajLisa(e)
		if not e.lis then return end
		for _, m in e.lis do m.Parent = nil end
		table.insert(lis9.wolne, e.lis)
		e.lis = nil
	end
	local function kopie(s, x) -- noga przy podaniu w chwili s: zamach i kopnięcie
		return okno(s - 0.05, s, s + 0.05, s + 0.16, x) - 0.7 * okno(s - 0.17, s - 0.08, s - 0.06, s - 0.01, x)
	end
	ZYCIE.dziewiatka = { czas = 7.0, przygotuj = przygotujLisa, schowaj = schowajLisa, gotowy = function() return lis9.wzor end, chwile = { { PUF_9, "puf" } } }
	for i = 1, 7 do table.insert(ZYCIE.dziewiatka.chwile, { PODAJE_9[i], "podanie" }) end
	for _, c in { { SIATKA_9, "siatka" }, { KLIK_9, "klik" }, { 5.45, "ogony" } } do table.insert(ZYCIE.dziewiatka.chwile, c) end
	local function dwaj(p, g, x) -- → układ pary (zagroda; −X po prawej dla patrzącego: tam staje on), jak daleko od środka
		local k = p.z.k
		local ck, sk = abs(cos(p.kat)), abs(sin(p.kat))
		local a, b = max(0, g.hx + 1.0 - (3.66 * ck + 1.0 * sk) * k), max(0, g.hz + 1.0 - (3.66 * sk + 1.0 * ck) * k)
		local s = gladko(PUF_9, PUF_9 + 0.42, x) * (1 - gladko(KLIK_9 - 0.32, KLIK_9, x))
		return CF(p.x + (clamp(p.x, -a, a) - p.x) * s, 0, p.y + (clamp(p.y, -b, b) - p.y) * s) * KAT(0, p.kat, 0), BOK_9_ * k * s, s
	end
	local function skoki(x) return 0.42 * (sin(pi * udzial(PUF_9, PUF_9 + 0.42, x)) + sin(pi * udzial(KLIK_9 - 0.32, KLIK_9, x))) end -- jak wysoko obaj są w powietrzu (× k)
	local function cieszy(x) return if x > SIATKA_9 + 0.24 and x < SIATKA_9 + 1.14 then abs(sin(pi * (x - SIATKA_9 - 0.24) / 0.30)) else 0 end -- trzy podskoki
	function ZYCIE.dziewiatka.ruch(e, p, g, t)
		local k, x, G, w = p.z.k, e.x, e.gest, e.w
		w.pb = w.pb or {}
		table.clear(w.pb)
		G.podbij = w.pb
		if not x then
			G.mina, G.kop, G.rozkrok, G.polowa, G.krzywo, G.korona, G.merda, G.glowa, G.zgniot = nil, nil, nil, nil, nil, nil, nil, nil, nil
			p.poza, p.wisi = nil, 0
			local f = t / TEMPO_9 + 0.37 * e.nr
			local u, nr = f % 1, floor(f)
			w.od, w.do_, w.u = if nr % 2 == 0 then 2 + floor(3 * los(nr, 5)) else 6 + floor(3 * los(nr, 5)), if nr % 2 == 1 then 2 + floor(3 * los(nr + 1, 5)) else 6 + floor(3 * los(nr + 1, 5)), u
			w.pb[w.od], w.pb[w.do_] = 1 - gladko(0.05, 0.35, u), -0.45 * gladko(0.72, 0.95, u) -- jeden ogon podbija, drugi się nadstawia
			local nuda = 0.9 * (1 - p.bieg)
			local r = { nuda, 1.05, -0.42, -0.4 }
			G.lewa, G.prawa = r, r
			G.oko = V3((if nr % 2 == 0 then -1.05 else 1.05) * gladko(0.1, 0.3, u) * (if (nr // 2) % 4 == 3 then -0.8 else 1), 0, 0) -- patrzy tam, gdzie piłki akurat nie ma; raz na cztery podbicia zerka
			return
		end
		local C, d, s = dwaj(p, g, x)
		local obok = okno(PUF_9 + 0.1, PUF_9 + 0.45, SIATKA_9 + 0.50, SIATKA_9 + 0.80, x) -- stoją twarzą do siebie
		local kop = 0
		for i = 1, 7, 2 do kop += kopie(PODAJE_9[i], x) end
		kop += kopie(6.26, x)
		G.kop = if abs(kop) > 0.01 then kop else nil
		local wtem, patrzy, wstyd = okno(SIATKA_9 + 0.08, SIATKA_9 + 0.16, SIATKA_9 + 0.62, SIATKA_9 + 0.78, x), okno(SIATKA_9 + 0.66, SIATKA_9 + 0.84, KLIK_9 - 0.3, KLIK_9 - 0.1, x), okno(KLIK_9 + 0.34, KLIK_9 + 0.52, 6.0, 6.25, x)
		G.rozkrok = if wtem > 0 then wtem else nil
		G.polowa = 1 - gladko(0, 1, 1 - gladko(PUF_9, PUF_9 + 0.10, x))
		if x > KLIK_9 then G.polowa = 1 - sprezyscie(udzial(KLIK_9, KLIK_9 + 0.32, x)) end
		G.mina = if x > SIATKA_9 + 0.10 and x < SIATKA_9 + 0.72 then 1 elseif x > KLIK_9 + 0.40 and x < 6.2 then 2 else 0
		G.oko = if G.mina == 2 then nil elseif x < PUF_9 then V3(0, -0.3, 0) elseif x < SIATKA_9 then V3(0.9 * obok, 0, 0) else V3(1.0 * patrzy, 0, 0)
		local r = { max(0.9 * (1 - gladko(0.1, 0.4, x)), wtem, wstyd), if wtem > 0.05 then 0.4 else 1.05, if wtem > 0.05 then 0.85 else -0.42, if wtem > 0.05 then 0 else -0.4 }
		G.lewa, G.prawa = r, r
		G.korona = 6.5 * sin(pi * udzial(KLIK_9, KLIK_9 + 0.36, x)) - 1.3 * wstyd
		G.krzywo = 0.36 * gladko(KLIK_9 + 0.28, KLIK_9 + 0.38, x) * (1 - gladko(6.3, 6.6, x))
		G.merda = gladko(KLIK_9 + 0.40, KLIK_9 + 0.6, x) * (1 - gladko(6.5, 6.9, x))
		G.glowa = KAT(-0.42 * wtem, -0.55 * patrzy + 0.55 * wstyd, 0.05 * patrzy) -- w dół, gdzie przed chwilą była piłka; na tamtego; a na końcu byle nie na nas
		G.zgniot = 0.6 * (sin(pi * udzial(PUF_9 - 0.16, PUF_9 + 0.04, x)) + sin(pi * udzial(PUF_9 + 0.42, PUF_9 + 0.58, x)) + sin(pi * udzial(KLIK_9, KLIK_9 + 0.16, x)))
		local h = (skoki(x) + 0.20 * sin(pi * udzial(SIATKA_9 + 0.10, SIATKA_9 + 0.32, x))) * k
		p.wisi = h
		p.poza = (CF(p.x, 0, p.y) * KAT(0, p.kat, 0)):Inverse() * C * CF(-d, h, 0) * KAT(0, -1.0 * obok, 0)
		if x > PODAJE_9[1] and x < SIATKA_9 then patrza(g, p, 14) end
		local hop = cieszy(x) -- zagroda śmieje się razem z tamtym
		if hop > 0 then
			for _, q in g.p do if q ~= p and odleglosc(p, q) < 20 then q.hop = max(q.hop, 0.5 * hop * sqrt(q.z.k)) end end
		end
	end
	function ZYCIE.dziewiatka.kostki(e, p, g, t, K, cf)
		local k, x, w, m, inv = p.z.k, e.x, e.w, e.m, cf:Inverse()
		local dt = clamp(t - (w.t or t), 0, 0.2)
		w.t = t
		local R = 0.27 * k
		local function czubek(nr) return (inv * p.z.w[OGONY_9[nr]]) * (KIER_9[nr] * (1.18 * k)) + V3(0, 0.8 * R, 0) end
		local function podbita(u) return czubek(w.od):Lerp(czubek(w.do_), u) + V3(0, 1.0 * k * 4 * u * (1 - u), 0) end
		local function wZagrodzie(q, r) -- na ziemi nie wychodzi za płotek
			local a, b = wPlocie(g, q.X, q.Z, r)
			return V3(a, max(q.Y, r), b)
		end
		local cel
		local C, d
		if not x then
			cel = podbita(w.u)
			w.krec = (w.krec or 0) + 5 * dt
		else
			C, d = dwaj(p, g, x)
			local a, b = V3(-d + 0.80 * k, R, -0.40 * k), V3(d - 0.80 * k, R, -0.40 * k) -- gdzie piłka czeka na jego nogę i na nogę tamtego
			local za = V3(-d - 0.95 * k, R, 0.62 * k) -- za jego plecami
			local przed = V3(0.55 * k, R, -1.05 * k)
			local q
			if x < PODAJE_9[1] then
				local u = gladko(0, PUF_9, x)
				q = przed:Lerp(a, gladko(PUF_9 + 0.05, PODAJE_9[1] - 0.12, x)) + V3(0, 0.5 * k * abs(cos(2.5 * pi * u)) * (1 - u), 0)
			elseif x < PODAJE_9[8] then
				local i = 1
				while x >= PODAJE_9[i + 1] do i += 1 end
				local u = (x - PODAJE_9[i]) / (PODAJE_9[i + 1] - PODAJE_9[i])
				q = (if i % 2 == 1 then a:Lerp(b, u) else b:Lerp(a, u)) + V3(0, 0.30 * k * 4 * u * (1 - u), 0)
			elseif x < SIATKA_9 then
				q = b + V3(0, 0.10 * k * abs(sin(pi * (x - PODAJE_9[8]) / 0.17)), 0) -- tamten chwilę się zastanawia
			elseif x < KLIK_9 - 0.1 then
				local u = 1 - (1 - udzial(SIATKA_9, SIATKA_9 + 0.55, x)) ^ 1.8
				q = if u < 0.5 then b:Lerp(V3(-d + 0.70 * k, R, -0.40 * k), 2 * u) else V3(-d + 0.70 * k, R, -0.40 * k):Lerp(za, 2 * u - 1)
			else
				q = za:Lerp(przed, gladko(KLIK_9 - 0.1, KLIK_9 + 0.6, x))
			end
			cel = wZagrodzie(C * q, R)
			if x > 6.26 then -- podbija ją z powrotem na ogony
				local u = udzial(6.26, 6.95, x)
				local f = t / TEMPO_9 + 0.37 * e.nr
				local nr = floor(f)
				w.od, w.do_, w.u = if nr % 2 == 0 then 2 + floor(3 * los(nr, 5)) else 6 + floor(3 * los(nr, 5)), if nr % 2 == 1 then 2 + floor(3 * los(nr + 1, 5)) else 6 + floor(3 * los(nr + 1, 5)), f % 1
				cel = cel:Lerp(podbita(w.u), gladko(0, 1, u)) + V3(0, 1.3 * k * 4 * u * (1 - u), 0)
			end
			w.krec = (w.krec or 0) + (if x > PODAJE_9[1] and x < KLIK_9 then 13 else 7) * dt
		end
		if (x == nil) ~= (w.byl == nil) and w.pil then w.odch = w.pil - cel end -- wejście w popis i wyjście z niego: różnica zanika, zamiast przeskoczyć
		w.byl = x
		w.odch = (w.odch or ZERO) * exp(-9 * dt)
		local pil = cel + w.odch
		w.pil = pil
		pilka4(e, 1, CF(pil) * KAT(0, if C then p.kat else 0.6 * t, 0) * KAT(w.krec, 0, 0.3), if x then R else R * m)
		-- smuga za piłką
		w.slad = w.slad or {}
		table.insert(w.slad, 1, pil)
		w.slad[10] = nil
		for i = 1, 3 do
			local q = w.slad[2 * i + 1]
			if q and (q - pil).Magnitude > 0.5 * R then
				local b = (0.20 - 0.04 * i) * k * (if x then 1 else m)
				daj(e, 4 + i, CF(q) * KAT(i, 2 * i, 0), b, b, b, if x then SMUGA_9 else OBLOK_J, true)
			end
		end
		-- drugi lis
		local jest = x and x > PUF_9 and x < KLIK_9
		if jest and lis9.wzor and not e.lis then
			e.lis = table.remove(lis9.wolne) or { lis9.wzor.cialo:Clone(), lis9.wzor.noga:Clone() }
			for i, c in e.lis do
				c.Name = "Drugi"
				c.Size = (if i == 1 then lis9.wzor.cialo else lis9.wzor.noga).Size * k
				c.Parent = g.dom
			end
		elseif not jest then
			schowajLisa(e)
		end
		if e.lis then
			local obok = okno(PUF_9 + 0.1, PUF_9 + 0.45, SIATKA_9 + 0.18, SIATKA_9 + 0.40, x)
			local kop = 0
			for i = 2, 6, 2 do kop += kopie(PODAJE_9[i], x) end
			kop += kopie(SIATKA_9, x)
			local r = cieszy(x)
			local M = cf * C * CF(d, (skoki(x) + 0.42 * r) * k, 0) * KAT(0, 1.0 * obok, 0) * KAT(-0.05 * r, 0, 0.16 * sin(2 * pi * (x - SIATKA_9 - 0.24) / 0.60) * (if x > SIATKA_9 + 0.24 and x < SIATKA_9 + 1.14 then 1 else 0) + 0.02 * sin(4 * x))
			e.lis[1].CFrame, e.lis[2].CFrame = M, M * CF(lis9.wzor.staw * k) * KAT(1.05 * kop, 0, 0)
			for _, c in e.lis do c.Transparency = p.prze or 0 end
		end
		-- obłoczki: przy rozdwojeniu i przy złożeniu
		if x then
			for j, s in { PUF_9, KLIK_9 } do
				local u = (x - s) / 0.45
				if u > 0 and u < 1 then
					for i = 1, 7 do
						local a = TAU * (i + 0.5 * j) / 7
						local r, b = (0.75 + 0.9 * u) * k, 0.58 * k * sin(pi * min(1, u + 0.12))
						local q = C * V3(cos(a) * r, (1.5 + 0.95 * sin(a) * (0.7 + 0.6 * u)) * k, -0.8 * k)
						daj(e, 7 + i, CF(q.X, max(q.Y, 0.87 * b), q.Z) * KAT(2 * u + i, i, u), b, b, b, if i % 2 == 0 then OBLOK_J else OBLOK, true)
					end
				end
			end
		end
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
	if e.z.schowaj then e.z.schowaj(e) end -- to, co ma oprócz kostek (drugi lis)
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
	if z.przygotuj then task.spawn(z.przygotuj) end -- siatki do popisu budują się, zanim będą potrzebne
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
			if e.czeka < naj and p.stan ~= "radosc" and p.wejscie >= 1 and (not e.z.gotowy or e.z.gotowy()) then kto, naj = p, e.czeka end -- pierwszy ten, kto czeka najdłużej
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
		e.z.kostki(e, p, g, t, K, cf)
		for i = 1, ILE do e.sw[i] = cf * e.cf[i] end
		workspace:BulkMoveTo(e.cz, e.sw, BM)
	end
end

return Sekrety
