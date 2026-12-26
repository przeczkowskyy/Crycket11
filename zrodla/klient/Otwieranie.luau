--!native
--!optimize 2
-- Otwieranie kapsuły po golu. Cała scena jest funkcją czasu:
-- bramkarz bierze piłkę z siatki → kinowe zbliżenie: unosi ją nad głowę → rzuca w stronę kamery → piłka odbija się raz, ląduje przed kamerą
-- i zamyka się w kapsułę z uszami → trzy szarpnięcia, każde mocniejsze i z nowymi pęknięciami (toczy się po ziemi bez poślizgu) → cisza: światło wraca do środka
-- → skobel puszcza, wieko odskakuje na zawiasie, lecą odłamki krainy → wypływa szary orb i WSPINA SIĘ po rzadkościach → siada na ziemi i staje się bańką:
-- pod dużym pytajnikiem jadą sylwetki, coraz wolniej → bańka pęka, zwierzak spada na ziemię w zwykłej wielkości → WSPINA SIĘ po wielkościach (niżej)
-- → fala koloru odsłania wariant (GOLD, RAINBOW, DIAMOND, EMERALD, RUBY) → skok z obrotem i własny ruch radości → zwierzak zmienia się w iskry i małym orbem odlatuje
-- do zagrody (+Z boiska). Po końcu nic nie zostaje.
-- MIEJSCE: zawsze to samo, na wolnej murawie przed bramką pasa, który stoi w BoiskoDane.CF. Kamera jest między graczem a bramką, więc gracza nie widać.
-- SKIN KRAINY: każda strefa ma własną kapsułę (Dane/kapsula_<strefa>) i własne odłamki, strefę mówi zwierzak. Bramkarz podnosi zwykłą piłkę;
-- nad głową, w pierwszym rozbłysku zbliżenia (SKIN), piłka zmienia się w kulę krainy, więc widać ją już w zamachu i w całym rzucie.
-- Uszy, pas, zamek i ozdoby krainy wyskakują jak dotąd przy lądowaniu. Skin mówi tylko o krainie, nigdy o rzadkości.
-- SZCZERY ORB: do otwarcia nic nie zdradza klasy, światło jest neutralne. Po otwarciu orb jest szary i awansuje klasa po klasie (szary, zielony, niebieski,
-- fioletowy, złoty, MYTHIC, DIVINE, SECRET), aż stanie na Wzory.klasa wyniku. Każdy awans ma moc klasy, na której orb właśnie stoi (OtwieranieEfekty, MOC), więc gracz do końca
-- myśli „jeszcze!”, a scena nigdy nie udaje, że mogło być lepiej. Orb jest dla każdej wielkości taki sam: wielkość odsłania dopiero wspinaczka zwierzaka.
-- WIELKOŚCI PO KOLEI: każdy zwierzak ląduje najpierw jako zwykły. Każda większa wielkość z Katalog.ROZMIARY to osobny szczebel (SZCZEBLE): nabranie (przysiada i drży,
-- kostki lecą do niego), wybicie, w powietrzu rośnie szarpnięciami i coraz ciężej ląduje z napisem. Nabranie jest tylko przed szczeblem, który naprawdę przyjdzie:
-- na ostatnim zwierzak zaczyna się cieszyć. TITANIC łamie ziemię, GALACTIC przynosi noc i gwiazdy, INFINITE robi z nich znak nieskończoności.
-- SMALL nadyma się jak balon i z „pyk” maleje.
-- SEKRETNE (Katalog.SEKRETNE): kapsuła jest z krainy, w której padł gol (pole strefa wyniku), a scena aż do awansu na SECRET niczym się nie różni. Potem za orbem otwiera się
-- kocie oko w barwie zwierzaka, taśma pokazuje same „1 IN ?”, a po HUGE zamiast popisu idzie AKT (POPIS: caly = true, ok. 4,7 s): konfetti i brawa czekają na jego szczyt.
-- SKIP w czasie aktu przeskakuje go w całości, bo przewinięty byłby samym miganiem.
--   Otwieranie.przygotuj(strefa)          -- wcześniej, np. przy wejściu na boisko: buduje siatki, potem graj startuje od razu
--   local o = Otwieranie.graj({ wynik, pilka = nil | CFrame w świecie, bramkarz = nil | { kot = Postac, od = Klocki.pozy, t = czas }, kamera, napis = function(co, dane) end,
--       powrot = nil | CFrame | function() → CFrame, FOV })
--       -- nie oddaje klatek; bramkarz: kto podaje piłkę (od: poza, z której płynnie rusza); bez niego scena rusza od lądowania piłki
--       -- pilka: gdzie leży po golu (nil: w siatce); powrot: dokąd kamera wraca pod koniec (np. za kotka), bez tego zostaje przy zwierzaku
--       -- napis: "tasma" { szansa, nr, ile, klasa } przy każdej sylwetce, "licznik" { szansa } gdy liczba przewija się między nimi, "wynik" (wynik), "koniec",
--       -- "rozmiar" { id, nr } gdy zwierzak ląduje w kolejnej wielkości (nr: szczebel od 1; small: 0), "wariant" (wynik) gdy przejdzie fala koloru, "szansa" (wynik) gdy po nazwach wraca liczba
--       -- szansa w "tasma" i "licznik" jest zawsze całkowita; 1 znaczy „jeszcze nie wiadomo” (napis „1 IN ?”)
--   o:ustaw(dt) → koniec?    o:kamera() → CFrame, FOV    o:kino() → jak bardzo wsunięte są czarne pasy (0–1), nil po początku
--   o:przyspiesz(poczatek)   -- true: tylko początek z bramkarzem (o.szybkoP), bez tego cała reszta sceny (o.szybko)    o:usun()    o.klasa: 1–8
--   o.CH: chwile (sekundy z o.t); o.CH.dzwieki = { { chwila, co, ile } } po kolei, nazwy dla Dzwiek.kapsula. ile ma tylko część:
--       "awans" klasa 2–8 · "mrok" (świat gaśnie przed MYTHIC i SECRET) · "swit" (kolumny światła przed DIVINE) · "zapowiedz" (kocie oko, tylko sekretne zwierzaki, po awansie na SECRET; o.CH.oko) · "cisza" (tuż przed otwarciem) · "laduje" klasa · "nadyma" i "pyk" (SMALL) · na każdym szczeblu "nabiera", "rosnie", "lomot" 1–6 (BIG … INFINITE)
--       · "wariant" 1–5 (gold … ruby) · "skok" · "popis" nazwa gestu z tabeli POPIS ("tupie", "ryk", "laduje" …; same popisy: o.CH.popis = { { chwila, nazwa } })
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local Wspolne = RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local Crycket = RS:WaitForChild("Crycket")
local L = require(Wspolne:WaitForChild("Klocki"))
local S = require(Wspolne:WaitForChild("Siatki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Boisko = require(Crycket:WaitForChild("BoiskoDane"))
local Zwierzaki = require(Crycket:WaitForChild("Zwierzaki"))
local Siatka = require(Crycket.Zwierzaki:WaitForChild("Siatka"))
local E = require(script.Parent:WaitForChild("OtwieranieEfekty"))
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, clamp, abs, exp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.clamp, math.abs, math.exp, math.floor
local TAU, Y, BIEL = 2 * pi, Vector3.yAxis, Color3.new(1, 1, 1)
local PLASKO = V3(1, 0, 1)
local gladko, mix, los, wyjscie, sprezyscie, klucze = L.gladko, L.mix, L.los, L.wyjscie, L.sprezyscie, L.klucze
local krycie, barwa, rozmiar, kopia = E.krycie, E.barwa, E.rozmiar, E.kopia
local MOC, stop = E.MOC, E.stop
local NEON, GLADKI = Enum.Material.Neon, Enum.Material.SmoothPlastic
local O = {}
O.__index = O
local ORB = 0.64 -- promień orbu, dla każdej wielkości zwierzaka taki sam
local K0 = Katalog.wg.ROZMIARY.normal.skala -- w tej wielkości wchodzi każdy zwierzak
local NAJ = 8 -- najwyższa klasa

function O.przygotuj(strefa)
	for _, s in Katalog.STREFY do if not strefa or s.id == strefa then Zwierzaki.przygotuj("kapsula_" .. s.id) end end -- tylko skin tej krainy
	for _, id in { "orb", "znak" } do Zwierzaki.przygotuj(id) end
	E.przygotuj()
	for _, p in Katalog.PETY do if not strefa or p.strefa == strefa then Zwierzaki.przygotuj(p.id, "cien") end end
	for _, p in Katalog.SEKRETNE do Zwierzaki.przygotuj(p.id, "cien") end -- mogą wypaść w każdej krainie
end

---------------------------------------------------------------- popisy zwierzaków
-- POPIS: zwierzaki z trzech nowych krain opowiadają ruchem, kim są. dl: ile trwa w swoim tempie, wstep: ile z początku wolno pominąć, gdy scena jest krótka,
-- odj: o jaką część kamera cofa się na czas popisu, ch: { sekunda, co, drgnięcie kamery }, to samo czyta dźwięk (CH.popis). f(u, p, K) wpisuje do p: x w bok, z do widza, y w górę (wielkości zwierzaka), obr, poch, prz, g jak w _ruch,
-- os: gdzie jest oś pochylenia (promienie, − przód), srodek: pochylenie i przechył kręcą wokół środka, rad radość, lot: łapy jak w skoku; K[kość] = dodatkowy obrót kości.
-- Wszystko zaczyna się i kończy w zerze. Efekty do popisu: OtwieranieEfekty, POPISY; czytają ten sam czas u.
local function garb(u, a, b) return sin(pi * clamp((u - a) / (b - a), 0, 1)) end
local function luk(u, a, b) local x = clamp((u - a) / (b - a), 0, 1) return 4 * x * (1 - x) end
local function okno(u, a, b, c, d) return gladko(a, b, u) * (1 - gladko(c, d, u)) end
local function trzask(u, t0, sila) local q = u - t0 return if q > 0 then sila * exp(-12 * q) * cos(q * 22) else 0 end -- zgniecenie po lądowaniu
local ORBITA = KAT(0, 0, math.rad(-8)) * KAT(math.rad(-12), 0, 0) -- pochylenie pierścienia, jak w Zwierzaki
local LOK = { "Ogon1", "Ogon2", "Ogon3", "Ogon4" }
local SKRZELA = { Ogon1 = -0.34, Ogon2 = -0.06, Ogon3 = 0.30, Ogon4 = 0.34, Ogon5 = 0.06, Ogon6 = -0.30 } -- o ile rozchodzą się pióra skrzeli aksolotla
local POPIS = {
	mors = { dl = 1.02, odj = 0.10, wstep = 0.14, ch = { { 0.16, "klapie", 0.05 }, { 0.80, "kly" } }, f = function(u, p, K) -- klapie na brzuch, ślizga się tam i z powrotem, zadziera kły
		local x = clamp((u - 0.16) / 0.64, 0, 1)
		p.y, p.g = 0.36 * luk(u, 0, 0.16), trzask(u, 0.16, 0.32) - 0.10 * garb(u, 0.76, 1.02)
		p.poch, p.os = -0.42 * okno(u, 0.05, 0.16, 0.66, 0.82), -0.6
		p.x, p.prz, p.obr = 0.62 * sin(TAU * gladko(0, 1, x)), 0.13 * sin(TAU * x), 0.55 * sin(TAU * x + 0.5) * garb(x, 0, 1)
		K.Glowa = KAT(0.20 * okno(u, 0.1, 0.2, 0.7, 0.8) + 0.42 * garb(u, 0.74, 1.02), 0, 0)
	end },
	sowa = { dl = 1.24, wstep = 0.40, ch = { { 0.03, "macha" }, { 0.44, "macha" }, { 0.88, "laduje", 0.03 }, { 0.96, "snieg" } }, f = function(u, p, K) -- dwa podloty, drugi z obrotem, przysiad i otrząśnięcie śniegu
		p.y = 0.42 * luk(u, 0, 0.40) + 0.78 * luk(u, 0.42, 0.88)
		p.obr = TAU * gladko(0.44, 0.86, u) + 0.24 * sin((u - 0.94) * 34) * okno(u, 0.94, 1.0, 1.08, 1.24)
		p.g = 0.16 * garb(u, 0.34, 0.50) + 0.26 * garb(u, 0.86, 1.02)
		p.prz = 0.12 * sin((u - 0.94) * 34 + 0.8) * okno(u, 0.94, 1.0, 1.08, 1.24)
		local m = okno(u, 0, 0.05, 0.80, 0.90) * (0.45 + 0.75 * sin(TAU * u / 0.21)) + 0.35 * okno(u, 0.92, 1.0, 1.1, 1.24)
		p.rad, K.SkrzL, K.SkrzP = 0, KAT(0, 0, -m), KAT(0, 0, m)
	end },
	mamut = { dl = 1.34, wstep = 0.10, ch = { { 0.14, "trabi" }, { 0.64, "tupie", 0.10 }, { 1.02, "tupie", 0.06 } }, f = function(u, p, K) -- staje dęba z trąbą w górze i dwa razy tupie, z czapy sypie się śnieg
		p.poch = 0.58 * okno(u, 0, 0.24, 0.52, 0.64) + 0.24 * garb(u, 0.76, 1.02)
		p.g = trzask(u, 0.64, 0.24) + trzask(u, 1.02, 0.14)
		p.prz = 0.05 * sin(TAU * u / 0.5) * okno(u, 0.1, 0.25, 0.5, 0.62)
		K.UchoTraba = KAT(1.25 * okno(u, 0.04, 0.22, 0.86, 1.20) + 0.12 * sin(TAU * u / 0.24) * okno(u, 0.2, 0.3, 0.7, 0.9), 0, 0)
		local x = 0.45 * okno(u, 0.10, 0.24, 0.60, 0.72) - 0.25 * garb(u, 0.64, 0.86)
		K.UchoL, K.UchoP = KAT(0, 0, -x), KAT(0, 0, x)
	end },
	yeti = { dl = 1.56, odj = 0.08, wstep = 0.26, ch = { { 0.12, "piers" }, { 0.25, "piers" }, { 0.38, "piers" }, { 0.51, "piers" }, { 0.70, "skok" }, { 1.18, "laduje", 0.13 } }, f = function(u, p, K) -- bije się w pierś, skacze z łapami w górze, a lądowanie rozrzuca śnieg
		local bij, wgore = okno(u, 0, 0.10, 0.52, 0.62), okno(u, 0.60, 0.76, 1.12, 1.24)
		local a = 0.5 + 0.5 * cos(TAU * (u - 0.12) / 0.26) -- 1: lewa uderza, 0: prawa
		p.rad = 0
		p.prz, p.poch = 0.09 * bij * sin(TAU * (u - 0.06) / 0.26), 0.07 * bij
		p.y = 1.25 * luk(u, 0.70, 1.18)
		p.g = 0.24 * okno(u, 0.54, 0.68, 0.69, 0.76) - 0.10 * okno(u, 0.70, 0.78, 0.9, 1.0) + trzask(u, 1.18, 0.40)
		local duma = okno(u, 1.24, 1.36, 1.44, 1.56)
		local macha = 1.86 + 0.16 * sin(TAU * (u - 0.76) / 0.18) -- łapy są krótkie: wyżej chowałyby się za głową
		K.RekaL = KAT(bij * mix(1.75, 1.05, a), 0, bij * mix(0.15, 0.62, a) - macha * wgore - 0.45 * duma)
		K.RekaP = KAT(bij * mix(1.05, 1.75, a), 0, -bij * mix(0.62, 0.15, a) + macha * wgore + 0.45 * duma)
		K.Glowa = KAT(0.16 * bij + 0.18 * wgore + 0.12 * duma, 0, 0)
	end },
	narwal = { dl = 1.66, odj = 0.24, wstep = 0, ch = { { 0.26, "wyskok" }, { 1.02, "plusk", 0.07 }, { 1.30, "rog" } }, f = function(u, p, K) -- wyskakuje łukiem jak z wody, kręci się wokół osi, a na końcu unosi róg
		local x = clamp((u - 0.26) / 0.76, 0, 1)
		p.x = -1.50 * gladko(0, 0.28, u) + 2.75 * x - 1.25 * gladko(1.04, 1.38, u)
		p.y, p.srodek = 1.55 * luk(u, 0.26, 1.02), x > 0 and x < 1
		p.obr = 1.30 * okno(u, 0.08, 0.28, 1.02, 1.30)
		p.poch = (0.80 * cos(pi * x)) * okno(x, 0, 0.14, 0.86, 1) + 0.30 * okno(u, 1.18, 1.32, 1.50, 1.66)
		p.prz = TAU * gladko(0.12, 0.88, x)
		p.g = 0.26 * okno(u, 0.06, 0.22, 0.24, 0.32) + trzask(u, 1.02, 0.30)
		p.lot = garb(x, 0, 1)
		K.Ogon = KAT(0.35 * sin(TAU * x * 2) * garb(x, 0, 1), 0, 0)
	end },
	mysz = { dl = 1.04, odj = 0.08, wstep = 0.30, ch = { { 0.02, "biegnie" }, { 0.68, "hamuje" }, { 0.78, "uszy" } }, f = function(u, p, K) -- dwa kółka za ogonem, stop, strzyżenie uszami
		local x = clamp(u / 0.68, 0, 1)
		local f = 2 * TAU * gladko(0, 1, x)
		p.x, p.z, p.obr = 0.55 * sin(f), -0.40 * (1 - cos(f)), f + pi / 2 * okno(x, 0, 0.12, 0.86, 1)
		p.y, p.prz = 0.10 * abs(sin(TAU * 3 * x)), -0.20 * garb(x, 0, 1)
		p.g, p.rad = trzask(u, 0.68, 0.24), 0.3
		local s = sin(TAU * (u - 0.76) / 0.13) * okno(u, 0.76, 0.80, 0.92, 1.04)
		K.UchoL, K.UchoP = KAT(0, 0, 0.34 * s), KAT(0, 0, 0.34 * s)
	end },
	szop = { dl = 1.10, wstep = 0.18, ch = { { 0.02, "taniec" }, { 0.36, "taniec" }, { 0.84, "blysk" } }, f = function(u, p, K) -- taniec na boki z łapkami w górze, skłon z błyskiem gogli
		local q = okno(u, 0, 0.06, 0.62, 0.72)
		local s = sin(TAU * u / 0.68)
		p.x, p.prz, p.obr, p.y = 0.34 * s * q, 0.22 * s * q, 0.24 * s * q, 0.20 * abs(s) * q
		p.rad = q
		p.poch, p.os = -0.20 * okno(u, 0.68, 0.82, 0.92, 1.10), -0.5
		K.Glowa = KAT(-0.16 * okno(u, 0.66, 0.80, 0.90, 1.08), 0, 0)
	end },
	kameleon = { dl = 1.16, odj = 0.06, wstep = 0.30, ch = { { 0.06, "glitch" }, { 0.21, "glitch" }, { 0.36, "glitch" }, { 0.51, "glitch" }, { 0.64, "obrot" }, { 1.02, "laduje" } }, f = function(u, p, K) -- cztery płynne przeskoki w bok, potem pełny obrót
		p.x = 0.62 * gladko(0.06, 0.13, u) - 1.12 * gladko(0.21, 0.28, u) + 0.86 * gladko(0.36, 0.43, u) - 0.36 * gladko(0.51, 0.58, u)
		p.g = -0.10 * (garb(u, 0.05, 0.14) + garb(u, 0.20, 0.29) + garb(u, 0.35, 0.44) + garb(u, 0.50, 0.59)) + trzask(u, 1.02, 0.18)
		p.obr, p.y = TAU * gladko(0.62, 1.04, u), 0.34 * luk(u, 0.64, 1.02)
		p.rad = 0.6 * okno(u, 0.62, 0.7, 1.0, 1.1)
	end },
	pantera = { dl = 1.52, odj = 0.14, wstep = 0.18, ch = { { 0.04, "czai" }, { 0.40, "skok" }, { 0.94, "laduje", 0.05 } }, f = function(u, p, K) -- przyczaja się, długi sus z obrotem, dumne lądowanie
		local x = clamp((u - 0.40) / 0.54, 0, 1)
		p.x = -1.25 * gladko(0, 0.32, u) + 1.25 * gladko(0, 1, x) ^ 0.9
		p.y, p.lot = 1.15 * luk(u, 0.40, 0.94), garb(x, 0, 1)
		p.obr = 0.75 * okno(u, 0.06, 0.28, 0.40, 0.55) + TAU * gladko(0.05, 0.95, x) + 0.40 * okno(u, 1.02, 1.18, 1.36, 1.52)
		p.g = 0.28 * okno(u, 0.08, 0.28, 0.38, 0.46) - 0.10 * garb(x, 0, 0.6) + trzask(u, 0.94, 0.28)
		p.prz = 0.05 * sin(TAU * u / 0.17) * okno(u, 0.14, 0.2, 0.32, 0.38)
		p.rad = 0.2
		K.Glowa = KAT(0.20 * okno(u, 1.04, 1.18, 1.38, 1.52), 0, 0)
		K.Ogon = KAT(0, 0.35 * sin(TAU * u / 0.5) * okno(u, 1.0, 1.1, 1.4, 1.52), 0)
	end },
	trex = { dl = 1.66, odj = 0.08, wstep = 0.28, ch = { { 0.24, "tupie", 0.09 }, { 0.52, "tupie", 0.12 }, { 0.80, "ryk", 0.07 } }, f = function(u, p, K) -- dwa ciężkie tupnięcia i ryk
		p.prz = -0.17 * garb(u, 0, 0.25) + 0.19 * garb(u, 0.27, 0.53)
		p.y = 0.24 * luk(u, 0, 0.24) + 0.28 * luk(u, 0.27, 0.52)
		p.g = trzask(u, 0.24, 0.22) + trzask(u, 0.52, 0.26) + 0.20 * okno(u, 0.60, 0.74, 0.76, 0.84) - 0.07 * okno(u, 0.80, 0.88, 1.24, 1.40)
		local r, w = okno(u, 0.77, 0.86, 1.28, 1.44), okno(u, 0.58, 0.72, 0.76, 0.84)
		p.z, p.rad = -0.22 * w + 0.45 * r, r
		p.poch = 0.14 * w + 0.10 * r
		K.UchoSzczeka = KAT(-0.62 * r + 0.06 * r * sin(TAU * u / 0.16), 0, 0)
		K.Glowa = KAT(-0.12 * w + 0.12 * r, 0.16 * r * sin(TAU * (u - 0.80) / 0.60), 0)
	end },
	golab = { dl = 1.06, odj = 0.10, wstep = 0.10, ch = { { 0.16, "macha" }, { 0.34, "macha" }, { 0.52, "macha" }, { 0.86, "laduje" } }, f = function(u, p, K) -- chmurka ugina się jak trampolina, trzy machnięcia, wzlot z obrotem i miękkie lądowanie
		p.y = 1.0 * gladko(0.14, 0.52, u) * (1 - gladko(0.56, 0.86, u)) + 0.10 * garb(u, 0.86, 1.02)
		p.g = 0.30 * okno(u, 0, 0.10, 0.12, 0.20) - 0.12 * garb(u, 0.14, 0.40) + 0.16 * garb(u, 0.82, 1.0)
		p.obr = TAU * gladko(0.22, 0.82, u)
		local m = 0.95 * sin(TAU * (u - 0.115) / 0.18) * okno(u, 0.10, 0.16, 0.62, 0.72) + 0.45 * okno(u, 0.60, 0.72, 0.84, 1.0)
		p.rad, K.SkrzL, K.SkrzP = 0, KAT(0, 0, -m), KAT(0, 0, m)
	end },
	baran = { dl = 1.16, odj = 0.10, wstep = 0.12, ch = { { 0.12, "kopyto" }, { 0.40, "taran" }, { 0.58, "stop", 0.09 }, { 0.74, "runo" } }, f = function(u, p, K) -- cofa się z pochyloną głową, krótki taran z nagłym stopem, otrząśnięcie runa
		p.z = -0.75 * gladko(0, 0.34, u) + 1.35 * clamp((u - 0.40) / 0.18, 0, 1) ^ 1.8 - 0.60 * gladko(0.76, 1.14, u)
		p.poch, p.os = -0.24 * okno(u, 0.54, 0.62, 0.62, 0.78), -0.6
		p.g, p.y = 0.14 * okno(u, 0.14, 0.32, 0.38, 0.44) + trzask(u, 0.58, 0.22), 0.08 * abs(sin(TAU * u / 0.22)) * okno(u, 0, 0.05, 0.28, 0.36)
		local t = okno(u, 0.72, 0.78, 0.90, 1.10)
		p.prz, p.obr, p.rad = 0.14 * t * sin(TAU * (u - 0.72) / 0.17), 0.18 * t * sin(TAU * (u - 0.72) / 0.17 + 0.8), 0
		K.Glowa = KAT(-0.42 * okno(u, 0.06, 0.28, 0.58, 0.72) + 0.16 * t, 0, 0)
	end },
	lewek = { dl = 1.24, wstep = 0.10, ch = { { 0.04, "wdech" }, { 0.38, "ryk", 0.05 } }, f = function(u, p, K) -- wdech, ryk ze złotą falą, dumna kita
		local w, r = okno(u, 0, 0.28, 0.32, 0.42), okno(u, 0.36, 0.46, 0.72, 0.88)
		p.g, p.z, p.rad = 0.24 * w - 0.12 * r, -0.16 * w + 0.24 * r, 0.2 * r
		p.poch = 0.14 * w + 0.06 * r
		p.obr = 0.38 * okno(u, 0.84, 0.98, 1.10, 1.24)
		K.Glowa = KAT(0.12 * w + 0.20 * r + 0.14 * okno(u, 0.86, 0.96, 1.10, 1.24), 0, 0.05 * r * sin(TAU * u / 0.22))
		K.Ogon = KAT(-0.30 * okno(u, 0.80, 0.94, 1.12, 1.24), 0.50 * sin(TAU * (u - 0.80) / 0.36) * okno(u, 0.80, 0.90, 1.10, 1.24), 0)
	end },
	hydra = { dl = 1.60, odj = 0.12, wstep = 0.10, ch = { { 0.16, "glowa" }, { 0.32, "glowa" }, { 0.48, "glowa" }, { 1.02, "skok" }, { 1.40, "laduje", 0.07 } }, f = function(u, p, K) -- głowy budzą się po kolei, kiwają się w rytm, wspólny podskok
		local spi = gladko(0, 0.12, u)
		local function glowa(n, t0, faza, z)
			local a = -0.62 * spi * (1 - sprezyscie(clamp((u - t0) / 0.22, 0, 1))) -- śpi, potem podrywa się z przestrzeleniem
			local ryt = okno(u, 0.60, 0.70, 0.94, 1.02)
			a += 0.20 * ryt * sin(TAU * u / 0.32 + faza) + 0.22 * garb(u, 1.02, 1.40)
			K[n] = KAT(a, 0, z * (0.10 * ryt * sin(TAU * u / 0.32) - 0.14 * garb(u, 1.02, 1.40)))
		end
		glowa("UchoGlowaL", 0.16, 0, -1)
		glowa("UchoGlowaP", 0.32, pi, 1)
		glowa("Glowa", 0.48, pi / 2, 0)
		p.prz = 0.06 * okno(u, 0.60, 0.70, 0.94, 1.02) * sin(TAU * u / 0.64)
		p.y, p.lot, p.rad = 1.0 * luk(u, 1.04, 1.40), garb(u, 1.04, 1.40), 0
		p.g = 0.24 * okno(u, 0.92, 1.01, 1.02, 1.09) - 0.10 * garb(u, 1.04, 1.24) + trzask(u, 1.40, 0.34)
	end },
	kirin = { dl = 1.72, odj = 0.20, wstep = 0.14, ch = { { 0.10, "deba" }, { 0.56, "stopien" }, { 0.72, "stopien" }, { 0.88, "stopien" }, { 1.14, "laduje", 0.07 }, { 1.18, "meander" } }, f = function(u, p, K) -- staje dęba, sus łukiem po błękitnych schodkach, od kopyt idzie złoty meander
		local x = clamp((u - 0.50) / 0.64, 0, 1)
		p.x = -1.75 * gladko(0.02, 0.44, u) + 1.75 * gladko(0, 1, x)
		p.y = 1.35 * luk(u, 0.50, 1.14)
		p.poch = 0.62 * okno(u, 0.02, 0.22, 0.36, 0.52) + 0.42 * cos(pi * x) * okno(x, 0, 0.12, 0.88, 1) + 0.10 * okno(u, 1.28, 1.40, 1.56, 1.72)
		p.obr = 1.05 * okno(u, 0.10, 0.40, 0.86, 1.16)
		p.lot, p.rad = garb(x, 0, 1), 0.25
		p.g = 0.16 * okno(u, 0.40, 0.48, 0.49, 0.56) + trzask(u, 1.14, 0.24)
		local v = gladko(0, 0.35, u)
		K.OgonOrbita = ORBITA * KAT(0, 4.5 * TAU * (1 - (1 - min(1, u / 1.72)) ^ 2), 0) * ORBITA:Inverse() -- aureola rozpędza się i zwalnia
		local wach = v * (1 - gladko(1.48, 1.72, u))
		for i = 1, 4 do K[LOK[i]] = KAT(0.10 * wach, 0.10 * wach * sin(TAU * u / 0.8 - i), (i - 2.5) * 0.30 * wach) end -- loki rozchodzą się jak wachlarz
		K.Glowa = KAT(0.16 * okno(u, 1.20, 1.34, 1.54, 1.72), 0, 0)
	end },
	-- SEKRETNE (Katalog.SEKRETNE): „akt” zamiast gestu. caly: idzie we własnym tempie od początku do końca, więc scena czeka na niego (osCzasu); szczyt: sekunda, w której wszystko się dzieje (wtedy leci konfetti);
	-- mrok(u): jak bardzo gaśnie świat, tlo(u): ile zostaje ze zwykłych ozdób SECRET (promienie, tarcza, orbita), żeby nie zasłaniały aktu. W p dochodzą: twarz (0–1: głowa prosto do widza), oczy (0–1: zamknięte),
	-- odj, kc, fov: kamera dalej (część odległości), wyżej (wysokości zwierzaka), węziej (stopnie); razy: ile razy większe są części, których kość zaczyna się od razyCo. x, y, z liczą się tu bez żadnych ulg, w wielkościach zwierzaka; y < 0: pod ziemią.
	aksolotl = { dl = 4.55, caly = true, szczyt = 3.52, -- VOID AXOLOTL: ziemia otwiera się w czarną wodę, nurkuje w nią, przez chwilę widać same oczy i skrzela, cisza, wyskok w fontannie kostek, skrzela rozbłyskują
		ch = { { 0.04, "otchlan" }, { 0.60, "skok" }, { 1.08, "nurkuje", 0.06 }, { 1.46, "wynurza" }, { 2.30, "wdech" }, { 2.62, "fontanna", 0.16 }, { 3.10, "skrzela" }, { 3.50, "laduje", 0.12 }, { 3.72, "skrzela" } },
		mrok = function(u) return 0.80 * gladko(0, 0.45, u) * (1 - 0.45 * gladko(2.60, 2.95, u)) * (1 - gladko(3.50, 4.10, u)) end,
		tlo = function(u) return 1 - gladko(0, 0.25, u) + gladko(3.75, 4.20, u) end,
		f = function(u, p, K)
			local nurk, lot = clamp((u - 0.60) / 0.55, 0, 1), clamp((u - 2.62) / 0.88, 0, 1)
			p.rad = 0
			if u < 1.15 then -- zagląda w otchłań, przysiada, odbija się i wchodzi w nią pyskiem w dół
				p.y = if nurk < 0.40 then 1.15 * wyjscie(nurk / 0.40, 2) else 1.15 - 4.6 * ((nurk - 0.40) / 0.60) ^ 1.9
				p.poch, p.srodek, p.lot = -2.55 * gladko(0.18, 0.72, nurk), nurk > 0, garb(nurk, 0, 1)
				p.g = 0.30 * okno(u, 0.40, 0.56, 0.58, 0.68) - 0.16 * garb(u, 0.60, 0.95)
				K.Glowa = KAT(-0.34 * okno(u, 0.10, 0.28, 0.46, 0.60), 0.16 * sin(TAU * u / 0.5) * okno(u, 0.10, 0.2, 0.4, 0.52), 0)
			elseif u < 2.62 then -- pod wodą; wynurza same oczy i skrzela, rozgląda się, mruga i znika
				local w = okno(u, 1.42, 1.62, 2.10, 2.28)
				p.y = -3.45 + 2.05 * w
				p.x = 0.85 * -cos(pi * gladko(1.46, 2.20, u)) * w
				p.obr = 0.55 * cos(pi * gladko(1.46, 2.20, u)) * w
				p.oczy = garb(u, 1.84, 1.98)
			else -- wyskok: prosto w górę, dwie śruby, zawis twarzą do widza, potem spada na zamkniętą już ziemię
				local gora = wyjscie(clamp(lot / 0.52, 0, 1), 2.6)
				p.y = if lot < 0.66 then -3.0 + 4.75 * gora else 1.75 * (1 - ((lot - 0.66) / 0.34) ^ 2)
				p.obr, p.lot = 2 * TAU * wyjscie(clamp(lot / 0.56, 0, 1), 2), okno(lot, 0, 0.15, 0.8, 1)
				p.g = -0.24 * okno(lot, 0, 0.08, 0.20, 0.50) - 0.16 * okno(lot, 0.70, 0.90, 0.98, 1) + trzask(u, 3.50, 0.42)
				p.rad = max(okno(u, 2.95, 3.10, 3.25, 3.45), okno(u, 3.70, 3.84, 4.20, 4.50))
				local roz = max(okno(u, 3.00, 3.12, 3.30, 3.48), okno(u, 3.68, 3.80, 4.15, 4.50)) -- skrzela stają jak wachlarz i drżą
				p.razy, p.razyCo = 1 + 0.45 * roz, "OczySkrzela"
			for i, z in SKRZELA do K[i] = KAT(0, 0, z * roz) end
				K.Glowa = KAT(0.20 * okno(u, 3.70, 3.84, 4.15, 4.50), 0, 0.07 * roz * sin(TAU * u / 0.42))
				K.Ogon = KAT(0, 0.5 * sin(TAU * u / 0.40) * okno(u, 3.65, 3.8, 4.2, 4.5), 0)
			end
			p.odj, p.kc = 0.16 * okno(u, 0.05, 0.60, 3.45, 4.10), 0.10 * okno(u, 2.60, 2.95, 3.25, 3.60) - 0.12 * okno(u, 1.10, 1.50, 2.20, 2.62)
			p.fov = 4 * okno(u, 1.20, 2.55, 2.60, 2.72)
		end },
	kapibara = { dl = 4.70, caly = true, szczyt = 3.42, -- COSMIC CAPYBARA: siedzi i nic. Dookoła niej rozkręca się układ słoneczny, gubi się ciążenie, słońce na głowie wchłania planety i wybucha. Ona mruga
		ch = { { 0.10, "planeta" }, { 0.36, "planeta" }, { 0.62, "planeta" }, { 0.88, "planeta" }, { 1.20, "rozped" }, { 2.86, "wciaga" }, { 3.42, "supernowa", 0.14 }, { 3.86, "mruga" } },
		mrok = function(u) return 0.60 * gladko(0, 0.55, u) * (1 - 0.35 * gladko(3.40, 3.55, u)) * (1 - gladko(3.70, 4.35, u)) end,
		tlo = function(u) return 1 - gladko(0, 0.25, u) + gladko(4.30, 4.65, u) end,
		f = function(u, p, K)
			p.rad = 0
			p.oczy = max(garb(u, 1.02, 1.20), garb(u, 2.10, 2.28), okno(u, 3.80, 3.92, 4.02, 4.16)) -- trzy mrugnięcia; ostatnie, po wybuchu, leniwe
			p.y = 0.62 * gladko(1.25, 3.10, u) * (1 - clamp((u - 3.46) / 0.20, 0, 1) ^ 2) + 0.03 * sin(TAU * u / 1.1) * okno(u, 1.6, 2.4, 3.2, 3.42) -- unosi się na siedząco, nawet nie patrzy w dół
			p.g = trzask(u, 3.66, 0.20)
			p.prz = 0.035 * sin(TAU * u / 1.3) * okno(u, 1.6, 2.2, 3.0, 3.4)
			K.UchoL, K.UchoP = KAT(0, 0, 0.45 * garb(u, 4.18, 4.30)), KAT(0, 0, -0.45 * garb(u, 3.62, 3.74)) -- strzygnięcie uchem to cała reakcja
			p.razy, p.razyCo = 1 + 0.25 * gladko(1.2, 2.8, u) * (1 - gladko(3.42, 3.6, u)) + 0.95 * okno(u, 2.90, 3.26, 3.42, 3.50) - 0.45 * okno(u, 3.30, 3.40, 3.42, 3.46), "OczySlonce"
			K.OgonOrbita = ORBITA * KAT(0, 2 * TAU * (gladko(0.6, 3.4, u) ^ 2 + 0.5 * gladko(3.42, 4.4, u)) , 0) * ORBITA:Inverse()
			p.odj, p.kc = 0.14 * okno(u, 0.05, 1.0, 3.9, 4.55), 0.02 * okno(u, 0.05, 1.0, 3.9, 4.55)
			p.fov = 5 * okno(u, 1.5, 3.35, 3.38, 3.50)
		end },
	zacmienie = { dl = 4.80, caly = true, szczyt = 3.62, -- ECLIPSE DRAGON: wzbija się przed słońce, księżyc wchodzi na tarczę, skrzydła się rozkładają i zapala się korona; spada jak głaz i ryczy złotą falą, która oddaje światu dzień
		ch = { { 0.42, "wzbija" }, { 0.74, "macha" }, { 1.06, "macha" }, { 1.38, "gasnie" }, { 2.06, "korona" }, { 3.18, "tupie", 0.24 }, { 3.32, "wdech" }, { 3.62, "smoczy", 0.12 } },
		mrok = function(u) return 0.92 * gladko(1.30, 2.02, u) ^ 1.4 * (1 - 0.55 * gladko(2.04, 2.36, u)) * (1 - gladko(3.62, 4.20, u)) end, -- w koronie trochę jaśniej, żeby skrzydła było widać na tarczy księżyca
		tlo = function(u) return 1 - gladko(0, 0.25, u) end,
		f = function(u, p, K)
			local wis = gladko(0.42, 1.30, u)
			local spad = clamp((u - 2.98) / 0.20, 0, 1)
			p.rad = 0
			p.y = (1.45 * wis + 0.10 * sin(TAU * u / 1.1) * okno(u, 1.2, 1.5, 2.5, 2.8) + 0.30 * gladko(2.70, 2.98, u)) * (1 - spad ^ 2)
			p.g = 0.30 * okno(u, 0.08, 0.34, 0.40, 0.52) - 0.14 * okno(u, 0.42, 0.50, 0.6, 0.8) - 0.20 * okno(u, 2.98, 3.06, 3.16, 3.18) + trzask(u, 3.18, 0.34) + 0.16 * okno(u, 3.32, 3.54, 3.56, 3.64) - 0.10 * okno(u, 3.60, 3.70, 4.10, 4.30)
			p.lot = okno(u, 0.45, 0.7, 3.0, 3.16)
			local mach = 0.75 * sin(TAU * (u - 0.42) / 0.32) * okno(u, 0.40, 0.48, 1.34, 1.52) + 0.16 * sin(TAU * u / 0.9) * okno(u, 2.0, 2.2, 2.8, 2.95)
			local roz = okno(u, 1.88, 2.10, 2.94, 3.14) + okno(u, 3.56, 3.70, 4.24, 4.66) -- rozpostarte: w pełni zaćmienia i przy ryku
			local zwin = okno(u, 1.40, 1.70, 1.84, 1.98) -- wcześniej zwija je jak pelerynę
			K.SkrzL, K.SkrzP = KAT(0, 0.6 * zwin - 0.6 * roz, -(mach - 0.35 * roz)), KAT(0, 0.6 * roz - 0.6 * zwin, mach - 0.35 * roz)
			p.razy, p.razyCo = 1 + 0.75 * roz, "Skrz"
			local w, r = okno(u, 3.30, 3.52, 3.56, 3.66), okno(u, 3.60, 3.70, 4.16, 4.40)
			p.z = -0.18 * w + 0.22 * r
			p.poch = 0.20 * w + 0.05 * r + 0.10 * okno(u, 0.5, 0.8, 1.2, 1.6)
			K.Glowa = KAT(-0.22 * okno(u, 1.40, 1.70, 1.86, 2.00) + 0.30 * w + 0.10 * r, 0.10 * r * sin(TAU * u / 0.30), 0)
			K.Ogon = KAT(0, 0.4 * sin(TAU * u / 0.7) * okno(u, 0.6, 1.0, 4.2, 4.7), 0)
			p.oczy = okno(u, 1.50, 1.66, 1.88, 1.98) -- zamyka oczy, zanim zgaśnie słońce; otwiera je w koronie
			p.odj, p.kc = 0.16 * okno(u, 0.30, 1.10, 3.05, 3.60) + 0.08 * okno(u, 3.05, 3.60, 4.2, 4.7), 0.05 * okno(u, 0.5, 1.3, 2.8, 3.1)
			p.fov = 3 * okno(u, 1.3, 2.0, 2.06, 2.20)
		end },
}

---------------------------------------------------------------- oś czasu
local SRED = 2.9 -- średnica kapsuły; piłka ma 2 × Boisko.RP
local RP = Boisko.RP
-- początek: bramkarz chwyta piłkę, staje z nią przed bramką, unosi ją nad głowę, bierze zamach, rzuca; odbicie i lądowanie
local CHWYT, STOI, GORA, ZAMACH, RZUT, ODB, LAD = 0.52, 1.02, 1.24, 1.84, 2.20, 2.68, 2.88
local SKIN = GORA + 0.18 -- szczyt pierwszego rozbłysku nad głową: piłka zmienia się w kulę krainy
local POCZ = LAD - 0.52 -- stąd rusza scena, gdy nie ma bramkarza
local ZAT = LAD - 0.02 -- zatrzask krawędzi
local WST = { { LAD + 0.24, 0.34, 0.24 }, { LAD + 0.64, 0.38, 0.43 }, { LAD + 1.08, 0.46, 0.68 } } -- szarpnięcia: start, długość, przechył (radiany)
local HOP = { 0, 0.16, 0.42 } -- jak wysoko kapsuła podskakuje przy szarpnięciu
local CISZA = LAD + 1.54 -- po trzecim szarpnięciu wszystko nieruchomieje, a światło i kostki wracają do środka
local ZAM, OTW, ORBT = LAD + 1.80, LAD + 1.88, LAD + 1.94 -- skobel, wieko, wylot orbu
local KIWNIECIE = { { 0, 0 }, { 0.12, -0.13 }, { 0.36, 1 }, { 0.63, -0.40 }, { 0.83, 0.12 }, { 1, 0 } } -- zamach, przechył, odbicie z powrotem, spokój
local SZPARA = { 0.07, 0.13, 0.23 } -- o ile radianów uchyla się wieko
-- Czasy zależne od klasy (sekundy). odst: ile po poprzednim awansie (pierwszy po wylocie), stoi: ile orb stoi po ostatnim, zanim ruszy do bańki; ile: sylwetek, dl: rozpęd
-- z hamowaniem, zaw: ostatni, leniwy przeskok, nap: napięcie po nim, wyn: najkrócej od odsłonięcia do zniknięcia. Klasy 1–2 trwają tyle co przed 26.12.2026.
local KLASY = {
	{ odst = 0, stoi = 0.36, ile = 6, dl = 0.52, zaw = 0.32, nap = 0.35, wyn = 1.50 },
	{ odst = 0.30, stoi = 0.24, ile = 8, dl = 0.90, zaw = 0.42, nap = 0.38, wyn = 1.86 },
	{ odst = 0.34, stoi = 0.32, ile = 10, dl = 1.12, zaw = 0.50, nap = 0.43, wyn = 2.05 },
	{ odst = 0.42, stoi = 0.40, ile = 11, dl = 1.32, zaw = 0.56, nap = 0.50, wyn = 2.30 },
	{ odst = 0.54, stoi = 0.50, ile = 13, dl = 1.55, zaw = 0.64, nap = 0.55, wyn = 2.55 },
	{ odst = 1.15, stoi = 0.75, ile = 14, dl = 1.55, zaw = 0.70, nap = 0.60, wyn = 2.85 },
	{ odst = 1.12, stoi = 0.75, ile = 14, dl = 1.40, zaw = 0.70, nap = 0.60, wyn = 3.00 },
	{ odst = 1.32, stoi = 0.80, ile = 14, dl = 1.30, zaw = 0.70, nap = 0.60, wyn = 3.20 },
}
-- Szczeble wielkości po kolei: BIG, HUGE, COLOSSAL, TITANIC, GALACTIC, INFINITE. zaw: nabranie, czyli „czy będzie jeszcze większy?”, lot: wybicie i spadanie,
-- stoi: zatrzymanie klatki po uderzeniu, potem: ile stoi, zanim nabierze na następny; ciesz: najkrócej od ostatniego uderzenia do zniknięcia; skoki: w ilu szarpnięciach rośnie
local SZCZEBLE = {
	{ zaw = 0.30, lot = 0.42, stoi = 0.05, potem = 0.26, ciesz = 1.05, skoki = 1 },
	{ zaw = 0.42, lot = 0.50, stoi = 0.07, potem = 0.32, ciesz = 1.20, skoki = 2 },
	{ zaw = 0.58, lot = 0.62, stoi = 0.10, potem = 0.34, ciesz = 1.30, skoki = 3 },
	{ zaw = 0.66, lot = 0.66, stoi = 0.11, potem = 0.38, ciesz = 1.35, skoki = 2 },
	{ zaw = 0.72, lot = 0.72, stoi = 0.12, potem = 0.40, ciesz = 1.45, skoki = 3 },
	{ zaw = 1.00, lot = 0.85, stoi = 0.14, potem = 0.40, ciesz = 1.60, skoki = 4 },
}
local TEMPO = { 1, 1, 1, 0.77, 0.65, 0.59 } -- przy długiej wspinaczce szczeble przed ostatnim idą szybciej
local OKO, OKO_OD = 1.30, 0.60 -- zapowiedź tylko dla sekretnych, już po awansie na SECRET: za orbem otwiera się kocie oko; ile trwa i ile po awansie rusza
local SPADA = 0.15 -- ostatnia część lotu: spadanie
local NADYMA, PYKA = 0.42, 0.60 -- SMALL: jak długo się nadyma i jak długo potem skacze
-- „1 IN N” w kolejnych krokach: najpierw 1, czyli „1 IN ?” (Wzory.napisSzansy), potem rośnie do prawdziwej liczby, zawsze całkowite, każdy skok nie mniejszy
-- od poprzedniego; gdy N jest za małe na tyle kroków, pytajnik się powtarza
local function liczby(n, ile)
	local w = { [1] = if ile > 1 then 1 else n }
	local d = 1
	for i = 2, ile do
		local v = if i == ile then n else max(w[i - 1], min(n - (ile - i), max(w[i - 1] + d, floor(n ^ (((i - 1) / (ile - 1)) ^ 1.6) + 0.5))))
		d = max(d, if i < ile then min(v - w[i - 1], (n - v) // (ile - i)) else 0)
		w[i] = v
	end
	return w
end
local function osCzasu(s, w)
	local n = max(1, floor((w.szansa or 1) + 0.5))
	local kl = s.klasa
	local T = KLASY[kl]
	local kon = Katalog.wg.ROZMIARY[w.rozmiar] or Katalog.wg.ROZMIARY.normal
	s.kk, s.maly = kon.skala, kon.skala < K0
	s.CHWYT, s.RZUT, s.ODB, s.LAD, s.ZAT, s.WST, s.OTW, s.ORBT, s.SRED, s.RP, s.STRONA = CHWYT, RZUT, ODB, LAD, ZAT, WST, OTW, ORBT, SRED, RP, { 1, -1, 1 } -- STRONA: najmocniejsze szarpnięcie idzie od kotka
	-- wspinaczka po rzadkościach
	s.AW = { OTW }
	local t = ORBT
	for k = 2, kl do
		t += KLASY[k].odst
		s.AW[k] = t
	end
	s.MR = {} -- [klasa 6–8] = od kiedy zbiera się na ten awans: przed MYTHIC i SECRET świat gaśnie, przed DIVINE wstają kolumny światła
	for k = 6, kl do s.MR[k] = s.AW[k - 1] + 0.34 end
	s.tajny = Katalog.wg.PETY[w.id].tajny == true
	s.OKO = if s.tajny then t + OKO_OD else nil
	s.WYL = if s.OKO then s.OKO + OKO else t + T.stoi -- koniec zawisu
	s.SPAD = s.WYL + 0.36
	-- losowanie: szybko, coraz wolniej, a ostatnia sylwetka ledwo się przetacza; liczba ucieka w górę dopiero pod koniec
	local ile = T.ile
	local N = if s.tajny then table.create(ile, 1) else liczby(n, ile) -- sekretny nie ma „1 IN N”: do odsłonięcia stoi „1 IN ?”, potem jego procent
	s.kroki, s.BEB = {}, { { s.SPAD, 0.30 } }
	local ost
	for i = 1, ile do
		local u = min(1, (i - 1) / (ile - 2))
		local id
		if i == ile then
			id = w.id
		else
			local k = floor(los(i, 3.1 + s.z) * #s.losowe) + 1
			for j = 0, #s.losowe - 1 do
				id = s.losowe[(k + j - 1) % #s.losowe + 1]
				if id ~= ost and (i < ile - 1 or id ~= w.id) then break end
			end
		end
		ost = id
		local tk = s.SPAD + 0.10 + T.dl * (0.40 * u + 0.60 * u ^ 2.4) + (if i == ile then T.zaw else 0)
		s.kroki[i] = { t = tk, szansa = N[i], id = id, klasa = if i == ile then kl else min(kl, Wzory.klasaSzansy(s.strefa, N[i])) }
		if i == ile then -- prawie staje na przedostatniej, a potem jednak się przetacza
			table.insert(s.BEB, { tk - 0.62 * T.zaw, i - 1.02 })
			table.insert(s.BEB, { tk - 0.24 * T.zaw, i - 0.82 })
		end
		table.insert(s.BEB, { tk, i - 0.5 })
	end
	s.LK = s.kroki[ile].t
	s.ODS = s.LK + T.nap
	s.ZNIK = s.ODS + 0.10 -- kapsuła robi miejsce zwierzakowi
	-- wejście zwierzaka: L1 pierwsze lądowanie (zawsze w zwykłej wielkości), wzrost: szczeble wielkości, W0–W1 fala koloru, PZ skok z obrotem, RAD własny ruch radości
	s.L1 = s.ODS + 0.24
	local po = s.L1 + stop(kl) + 0.12
	s.wzrost = {} -- { id, nr, z: zaczyna nabierać, g: wybija się, u: ląduje, k0 i k: wielkość przed i po, + pola ze SZCZEBLE }
	if kon.skala > K0 then
		local lista = {}
		for _, r in Katalog.ROZMIARY do if r.skala > K0 and r.skala <= kon.skala then table.insert(lista, r) end end
		table.sort(lista, function(a, b) return a.skala < b.skala end)
		local k0, q = K0, if kl <= 3 then 0.88 else 1 -- pospolite sceny są krótkie, więc i szczeble mają szybsze
		for nr, r in lista do
			local x, f = SZCZEBLE[min(nr, #SZCZEBLE)], q * (if nr < #lista then TEMPO[min(#lista, #TEMPO)] else 1)
			local g = po + x.zaw * f
			table.insert(s.wzrost, { id = r.id, nr = nr, z = po, g = g, u = g + x.lot * f, k0 = k0, k = r.skala, stoi = x.stoi, skoki = x.skoki, ciesz = x.ciesz * q, bok = 0 })
			k0, po = r.skala, g + (x.lot + x.potem) * f + x.stoi
		end
		local ost2 = s.wzrost[#s.wzrost]
		s.UD = ost2.u
		po = s.UD + ost2.stoi + 0.10
	elseif s.maly then
		s.NAD = po - 0.06
		s.PYK = s.NAD + NADYMA
		po = s.PYK + PYKA
	end
	s.BUM = s.UD or s.L1 -- najcięższe uderzenie
	s.moc = Katalog.wg.WARIANTY[w.wariant].nr - 1 -- siła wariantu: 1 gold … 5 ruby
	if w.wariant ~= "zwykly" and E.AKCENT[w.wariant] then
		s.W0, s.W1 = po, po + 0.30 + 0.02 * kl + 0.05 * max(0, s.moc - 3)
		po = s.W1 + 0.10
	end
	local pop = POPIS[w.id]
	if #s.wzrost == 0 and not s.maly and not pop then -- własny popis zastępuje wspólny skok z obrotem; mały już się odbijał, a dużego obróciło w powietrzu
		s.PZ, s.PD = po, if kl > 1 then 0.50 else 0.34
		s.HP = if kl == 1 then 0.45 else 0.75 + 0.18 * min(kl, 6) -- wysokość skoku
		po = s.PZ + s.PD + 0.08
	end
	s.RAD = po
	s.KY = max(s.ODS + T.wyn, po + (if pop and pop.caly then 0.06 + pop.dl + 0.08 elseif pop then max(0.48, (pop.dl - pop.wstep) / 1.5 + 0.12) else 0.48), if s.UD then s.UD + s.wzrost[#s.wzrost].ciesz else 0, if s.UD and s.W1 then s.W1 + 0.95 else 0) -- zwierzak zmienia się w iskry; przedtem jest czas nacieszyć się nim i przeczytać trzy linijki
	if pop and pop.caly then
		s.pop, s.popV, s.popOd = pop, 1, 0
		s.KONF = s.RAD + 0.06 + pop.szczyt -- konfetti czeka na szczyt aktu
	elseif pop then -- popis przyspiesza najwyżej półtora raza; gdy i to za mało, zaczyna się od środka
		local d = s.KY - 0.06 - s.RAD - 0.06
		local v = clamp(pop.dl / d, 0.88, 1.5)
		s.pop, s.popV, s.popOd = pop, v, clamp(pop.dl - d * v, 0, pop.wstep)
	end
	s.KON = s.KY + 0.66 -- przy dalekim powrocie kamery trochę później (ulozenie)
	s.DOD = s.W0 or s.UD or s.PYK or s.L1 -- od tej chwili wolno napisać całą wielkość i wariant
	s.LICZ = if s.UD or s.PYK or s.W1 then min(s.KY - 0.38, max(s.UD or 0, s.PYK or 0, s.W1 or 0) + 0.70) else nil -- po nazwie wielkości i wariantu wraca „1 IN N”
	s.PUE = min(s.KY - 0.1, max(s.UD or 0, s.W1 or 0, s.PYK or 0, s.L1) + 0.25) -- koniec puenty: do tej chwili przyspieszona scena pokazuje wszystko po kolei
end
local function chwile(s) -- to, co ma swój dźwięk
	local d = {}
	local function daj(t, co, ile) if t then table.insert(d, { t, co, ile }) end end
	if s.bram then d = { { CHWYT, "podnosi" }, { GORA, "unosi" }, { ZAMACH + 0.08, "zamach" }, { RZUT, "rzut" }, { ODB, "odbicie" } } end
	daj(LAD, "ladowanie")
	for i, w in WST do daj(w[1], "drga", i) end
	daj(CISZA, "cisza")
	daj(OTW, "otwarcie")
	for k = 2, s.klasa do daj(s.AW[k], "awans", k) end
	daj(s.MR[6], "mrok")
	daj(s.MR[7], "swit")
	daj(s.MR[8], "mrok")
	daj(s.OKO, "zapowiedz")
	daj(s.L1, "laduje", s.klasa)
	daj(s.NAD, "nadyma")
	daj(s.PYK, "pyk")
	for i, w in s.wzrost do daj(w.z, "nabiera", i) end
	for i, w in s.wzrost do daj(w.g, "rosnie", i) end
	for i, w in s.wzrost do daj(w.u, "lomot", i) end
	daj(s.W0, "wariant", s.moc)
	if s.klasa > 1 then daj(s.PZ, "skok") end
	local pop = {}
	for _, x in if s.pop then s.pop.ch else {} do
		local t = s:_kiedyP(x[1])
		if x[1] >= s.popOd and t < s.KY - 0.08 then
			table.insert(pop, { t, x[2] })
			table.insert(d, { t, "popis", x[2] })
		end
	end
	table.sort(d, function(a, b) return a[1] < b[1] end)
	s.CH = { popis = pop,
		poczatek = s.t, podniesienie = CHWYT, gora = GORA, zamach = ZAMACH, rzut = RZUT, odbicie = ODB, zatrzask = ZAT, ladowanie = LAD,
		wstrzasy = { WST[1][1], WST[2][1], WST[3][1] }, cisza = CISZA, zamek = ZAM, otwarcie = OTW, awanse = s.AW, mroki = s.MR, oko = s.OKO, spadek = s.SPAD,
		kroki = s.kroki, odsloniecie = s.ODS, uderzenie = s.L1, wzrost = s.wzrost, lomot = s.UD, pyk = s.PYK, dodatek = s.DOD, liczba = s.LICZ, wariant = s.W0, wariantKoniec = s.W1, powrot = s.KY, koniec = s.KON, dzwieki = d,
	}
end
-- przechył kapsuły (radiany, + od kotka), uchylenie wieka, światło w szparze, numer szarpnięcia i wysokość podskoku
local function kiwa(s, t)
	local kat, szp, moc, nr, hop = 0, 0, 0, 0, 0
	for i, w in WST do
		local u = (t - w[1]) / w[2]
		if u > 0 then nr = i end
		if u > 0 and u < 1 then
			kat = w[3] * s.STRONA[i] * klucze(KIWNIECIE, u, 2)
			local p = max(0, sin(pi * min(1, u / 0.80))) ^ 0.8
			szp, moc = SZPARA[i] * p, (0.45 + 0.25 * i) * p
			hop = HOP[i] * max(0, sin(pi * clamp((u - 0.06) / 0.56, 0, 1)))
		end
	end
	return kat, szp, moc, nr, hop
end

---------------------------------------------------------------- miejsca. Układ bramki BR: zero na środku linii bramkowej, +X w prawo na ekranie, +Z na boisko
local BR = Boisko.CF * Boisko.BRAMKA
local W_SIATCE = V3(0.5, RP, -1.75) -- piłka po golu, gdy nikt nie powie, gdzie leży
local RZUCA = V3(2.2, 0, 2.4) -- stąd bramkarz rzuca: krok przed bramką, żeby piłka nad głową minęła poprzeczkę
local SKOS_KAM = math.rad(20) -- kamera stoi trochę z prawej i patrzy w lewo w głąb: bramka i bramkarz są w tle po prawej, zwierzak na środku
local BOK, GLAB = 8.0, 12.0 -- o ile bramkarz jest w prawo i dalej od zwierzaka
local BANKA, SYLW, PYT = 2.3, 2.75, 1.4 -- promień bańki, wysokość sylwetki i pytajnika nad nią
-- Górna trzecia część ekranu jest na liczbę i nazwę: zwraca wysokość, na którą patrzy kamera z wysokości h i odległości dal,
-- żeby czubek (wys) był najwyżej `gora` połowy ekranu nad środkiem.
local function celuj(h, dal, wys, fov, gora)
	local tg = math.tan(math.rad(fov / 2))
	local czubek = math.atan((wys - h) / dal) - math.atan(gora * tg)
	local srodek = math.atan((0.5 * wys - h) / dal) + math.atan(0.21 * tg)
	return h + dal * math.tan(max(czubek, srodek))
end
-- u: 0–1 postęp w obrębie kadru → skąd, na co, FOV. 1: kapsuła w dolnej połowie ekranu, 2: bańka z sylwetkami; 3: orb we wspinaczce, u: ile awansów za nim
local function kadr(s, nr, u, odj)
	local cel, dal, h, y, fov = nil, 0, 0, 0, 50
	if nr == 1 then
		cel, dal, h, y = s.C + s.R * 1.7, mix(7.7, 7.2, u), 3.3, 3.0
	elseif nr == 2 then
		dal, h = mix(8.4, 8.0, u), 2.9
		cel, y = s.Q - s.R * 0.35, celuj(h, dal, 2 * BANKA, 50, 0.40)
	else -- z każdym awansem bliżej, a przy MYTHIC daleko w tył, żeby zmieścił się słup
		local w = max(0, s.rO - 0.58) -- większy orb: dalej i wyżej
		cel, dal, h, y, fov = s.C + s.R * mix(1.5, 0.7, min(1, u / 4)), 7.3 - 0.34 * min(u, 4) + 3.4 * odj + 3.6 * w, 3.0 + 0.4 * odj + 0.8 * w, 3.0 + 0.10 * min(u, 4) + 0.5 * odj + 1.25 * w, 50 - 0.8 * min(u, 4) + 3 * odj
	end
	return cel + s.F * dal + Y * h, cel + Y * y, fov
end
local function miejsce(s, k) -- większy stoi trochę w prawo i dalej, żeby nie wszedł w kamerę; naprawdę ogromny wychodzi do przodu, żeby zadem nie wszedł w bramkę
	local d = s.dane.r * (k - K0)
	local q = s.Q + (s.R * 0.25 - s.F * 0.45) * min(d, s.dane.r * 2.25)
	local z = BR:PointToObjectSpace(q).Z - 1.05 * s.dane.r * k
	return q + s.F * max(0, 4.6 - z)
end
local function kadrZwierzaka(s, k) -- cały zwierzak w wielkości k pod napisami; większy zajmuje większą część ekranu, inaczej odjazd kamery zjadłby cały wzrost
	local Q, rk, wys = miejsce(s, k), s.dane.r * k, s.dane.wys * k
	local fov = 50 + 6 * clamp((k - 2.5) / 0.7, 0, 1) + 6 * clamp((k - 3.5) / 3, 0, 1) -- olbrzymy: trochę szerszy kadr zamiast cofania się
	local dal = clamp(wys / ((0.95 + 0.02 * clamp(k - K0, 0, 2)) * math.tan(math.rad(fov / 2))) + 0.75 * rk, 7.8, 46)
	local h = 2.0 + 0.30 * wys
	local cel = Q + s.R * (0.085 * dal)
	return { p = cel + s.F * dal + Y * h, c = cel + Y * celuj(h, dal, wys, fov, 0.295), fov = fov, dal = dal }
end
-- F: od sceny do widza, R: w prawo na ekranie
local function ulozenie(s, a, kam)
	local BI = BR:Inverse()
	s.y = BR.Y
	s.kam0 = kam
	s.F = BR:VectorToWorldSpace(V3(sin(SKOS_KAM), 0, cos(SKOS_KAM)))
	s.R = Y:Cross(s.F)
	s.rk, s.wysK = s.dane.r * s.kk, s.dane.wys * s.kk
	s.K2 = BR * RZUCA
	s.Q = s.K2 - s.R * BOK + s.F * GLAB
	s.C = s.Q - s.R * 4.2 - s.F * 0.8
	s.Q2 = miejsce(s, s.kk)
	s.kZ1, s.kZ2 = kadrZwierzaka(s, K0), kadrZwierzaka(s, s.kk) -- zwykła wielkość i gotowy zwierzak
	for _, w in s.wzrost do w.kadr, w.Q = kadrZwierzaka(s, w.k), miejsce(s, w.k) end
	s.przod = CFrame.lookAlong(Vector3.zero, s.F).Rotation -- przodem do widza
	-- piłka po golu
	local p = if a.pilka then BI * a.pilka.Position else W_SIATCE
	if not a.pilka or p.Magnitude > 16 or p.Z < -3.4 then p = W_SIATCE end
	s.obrB = if a.pilka then a.pilka.Rotation else s.przod
	s.B = BR * V3(p.X, max(RP, p.Y), p.Z)
	s.B1 = s.C - (s.C - s.K2).Unit * 3.4 -- tu odbija się od murawy
	local b = a.bramkarz
	if b and b.kot then
		local cf = b.od and b.od.kosci.LowerTorso or BR * CF(3, 1, 1.4) * KAT(0, pi, 0)
		local k0, d0 = BI * cf.Position, BI:VectorToWorldSpace(cf.LookVector)
		k0 = V3(clamp(k0.X, -10.5, 10.5), 0, clamp(k0.Z, -2, 11))
		-- staje obok piłki, bokiem do kamery i jak najmniej w siatce; gdy piłka leży przed bramką, staje za nią, żeby jej nie zasłonić
		local przed = p.Z > 0.4
		local k1 = p * PLASKO + V3(if k0.X >= p.X then 1 else -1, 0, if przed then -0.8 else 0.25).Unit * 2.05
		k1 = V3(clamp(k1.X, -4.7, 4.7), 0, max(-0.9, k1.Z))
		local function kat(v) return math.atan2(-v.X, -v.Z) end
		local h0, h1 = kat(d0), kat(p - k1)
		local h2 = kat(BI:VectorToWorldSpace(s.C + s.F * 6 - s.K2)) -- do kamery
		h1 = h0 + (h1 - h0 + pi) % TAU - pi
		h2 = h1 + (h2 - h1 + pi) % TAU - pi
		s.bram = { kot = b.kot, od = b.od, t = b.t or 0, k0 = k0, k1 = k1, h0 = h0, h1 = h1, h2 = h2, kamX = if przed then 0.5 * p.X else p.X + (if k1.X >= p.X then -5.5 else 5.5), kroki = max(1, floor((k1 - k0).Magnitude / 2.2 + 0.5)), poza = { ped = Vector3.zero }, pilka = { r = RP } }
		s.wyrzut = s:_wLapach(RZUT)
		-- ogromny zwierzak zasłoniłby bramkarza, więc na każdym szczeblu bramkarz odskakuje w bok: tyle, żeby jego głowa wyszła zza boku zwierzaka
		local krok = 0
		for _, w in s.wzrost do
			local kz = CFrame.lookAt(w.kadr.p, w.kadr.c)
			local function x(q) local v = kz:PointToObjectSpace(q) return v.X / -v.Z end
			local brzeg = x(w.Q + s.R * (1.35 * s.dane.r * w.k) + Y * (0.4 * s.dane.wys * w.k))
			local od = krok
			while krok < 26 and x(BR * (RZUCA + V3(krok - 1.5, 4, 0))) < brzeg do krok += 0.25 end
			w.bok = krok - od
		end
	end
	-- skąd rusza kamera; gdy patrzyła z daleka (pominięty skill, panel admina), ekran jest zasłonięty pasami, więc od razu staje na swoim miejscu
	s.ciecie = (kam.Position - (BR * V3(0, 5, 15))).Magnitude > 24
	local q = a.powrot
	if type(q) == "function" then q = q() end
	if q then s.KON += clamp(((q.Position - s.kZ2.p).Magnitude - 25) * 0.006, 0, 0.4) end
end

---------------------------------------------------------------- bramkarz: idzie po piłkę, schyla się, unosi ją nad głowę, rzuca, potem patrzy i reaguje na wynik
-- { chwila, pochylenie (stopnie), o ile niżej biodra }
local SKLON = { { 0, 4, 0 }, { 0.24, 12, 0.10 }, { CHWYT, 60, 0.42 }, { CHWYT + 0.10, 56, 0.38 }, { 0.88, 4, 0.02 }, { GORA, -5, 0 }, { ZAMACH, -4, 0.02 }, { ZAMACH + 0.23, -25, 0.18 }, { RZUT, 30, 0 }, { RZUT + 0.16, 40, 0.10 }, { RZUT + 0.52, 4, 0 } }
-- piłka w łapach, w układzie bramkarza: { chwila, wysokość, do przodu }
local LAPY = { { CHWYT, 0.95, 2.0 }, { 0.68, 1.75, 2.05 }, { 0.90, 2.55, 1.95 }, { 1.06, 4.5, 2.35 }, { GORA + 0.02, 6.08, 0.72 }, { ZAMACH, 6.10, 0.70 }, { ZAMACH + 0.23, 5.9, -0.75 }, { RZUT, 6.0, 2.1 } }
function O:_stoi(t) -- → gdzie stoi bramkarz (świat, przodem w −Z), siła kroku, faza kroku
	local b = self.bram
	local x1, x2 = gladko(0, CHWYT - 0.14, t), gladko(CHWYT + 0.06, STOI + 0.06, t)
	local p = b.k0:Lerp(b.k1, x1):Lerp(RZUCA, x2)
	local h = mix(mix(b.h0, b.h1, gladko(0, 0.30, t)), b.h2, gladko(CHWYT + 0.04, 0.94, t))
	local idzie = 4 * max(x1 * (1 - x1), x2 * (1 - x2))
	for _, w in self.wzrost do
		if w.bok > 0 and t > w.g then
			local q = gladko(w.g, w.u - 0.06, t)
			p += V3(w.bok * q, (0.25 + 0.12 * w.bok) * 4 * q * (1 - q), 0)
		end
	end
	return BR * CF(p) * KAT(0, h, 0), 0.42 * idzie, TAU * (b.kroki * x1 + 1.5 * x2)
end
function O:_wLapach(t) -- środek piłki, dopóki nie wyleci z łap
	local s = self
	local r = s.y + RP
	local lezy = V3(s.B.X, r + max(0, s.B.Y - r) * (1 - clamp(t / 0.24, 0, 1) ^ 2), s.B.Z) -- po golu mogła jeszcze być w powietrzu
	if t <= CHWYT then return lezy end
	local p = (s:_stoi(t)) * V3(0, klucze(LAPY, t, 2), -klucze(LAPY, t, 3))
	if t > GORA and t < ZAMACH then p += Y * (0.05 * sin((t - GORA) * 40)) end
	return lezy:Lerp(p, gladko(CHWYT, CHWYT + 0.20, t))
end
local function parabola(t0, dl, t) return sin(pi * clamp((t - t0) / dl, 0, 1)) end
function O:_bramkarz(t)
	local s, b = self, self.bram
	if not b then return end
	local cf, bieg, faza = s:_stoi(t)
	local q = b.poza
	local skok, rad_, gl, wz, sm, kol, obr = 0, 0, 0, 0, gladko(0.05, 0.35, t) * (1 - gladko(GORA - 0.02, GORA + 0.14, t)), 0, 0 -- smutny tylko, gdy podnosi piłkę
	local wzrok = 0.10 * sin(s.zegar * 0.9)
	if t > ZAMACH then skok = 0.55 * parabola(ZAMACH + 0.22, 0.34, t) end
	for i, w in WST do -- podskakuje razem z kapsułą, coraz bardziej ciekawy
		skok += (0.12 + 0.12 * i) * parabola(w[1] + 0.12, 0.26, t)
	end
	-- każdy awans orbu cieszy go bardziej, a gdy zbiera się na MYTHIC i wyżej, łapie się za głowę
	for k = 2, s.klasa do
		skok += (0.10 + 0.14 * min(k, 6)) * parabola(s.AW[k] + 0.03, 0.30 + 0.03 * min(k, 6), t)
		if k >= 4 then rad_ = max(rad_, gladko(s.AW[k], s.AW[k] + 0.12, t) * (1 - gladko(s.AW[k] + 0.32, s.AW[k] + 0.52, t))) end
	end
	for k = 6, s.klasa do gl = max(gl, gladko(s.MR[k], s.MR[k] + 0.22, t) * (1 - gladko(s.AW[k] - 0.02, s.AW[k] + 0.10, t))) end
	local lapie = 0
	for _, w in s.wzrost do -- ciężki zwierzak podrzuca go razem z ziemią, a od HUGE bramkarz łapie się za głowę już przy nabieraniu
		skok += min(1.5, 0.30 * w.k) * parabola(w.u + 0.04, 0.30 + 0.05 * min(w.k, 4), t)
		if w.nr > 1 then lapie = max(lapie, gladko(w.z, w.z + 0.16, t) * (1 - gladko(w.u + 0.04, w.u + 0.22, t))) end
	end
	local e = t - s.ODS - 0.12
	if e > 0 then
		local kon = 1 - gladko(s.KON - 0.20, s.KON - 0.02, t)
		local w = gladko(0, 0.20, e) * kon
		if s.klasa >= 5 then
			rad_ = w
			skok = max(skok, (if s.klasa >= 6 then 2.0 else 1.5) * abs(sin(e * 7.2)) * kon)
			if s.klasa >= 6 then obr = TAU * gladko(0.10, 0.75, e) end -- salto radości dookoła siebie
		elseif s.klasa == 4 then -- nie wierzy własnym oczom
			local wierzy = gladko(s.BUM + 1.0, s.BUM + 1.4, t)
			gl, kol = w * (1 - wierzy), w * (1 - wierzy) * 0.16 * sin(e * 11)
			rad_ = max(rad_, w * wierzy)
			skok = max(skok, 0.7 * sin(pi * clamp(e / 0.34, 0, 1)))
		elseif s.klasa == 3 then
			rad_ = w * (1 - gladko(0.75, 1.05, e))
			skok = max(skok, 0.9 * abs(sin(pi * min(e, 0.9) / 0.45)))
		else -- „no cóż”
			wz = w * (1 - gladko(0.85, 1.15, e))
			skok = max(skok, 0.16 * wz * abs(sin(e * 9)))
			wzrok += 0.35 * wz
		end
	end
	if s.KONF and t > s.RAD then -- cały akt sekretnego ogląda z łapami na głowie, cieszy się dopiero od szczytu
		local w = gladko(s.RAD + 0.20, s.RAD + 0.50, t) * (1 - gladko(s.KONF, s.KONF + 0.25, t))
		lapie, skok = max(lapie, w), skok * (1 - w)
	end
	gl = max(gl, lapie)
	rad_ *= 1 - lapie
	q.t, q.dt, q.bieg, q.faza = b.t + s.zegar, 1 / 60, bieg, faza
	q.sklon, q.kuca = klucze(SKLON, t, 2) - 6 * gl, klucze(SKLON, t, 3) + 0.10 * gl
	q.skok, q.radosc, q.smutek, q.wzrok = skok, rad_, sm, wzrok
	q.zaGlowe, q.wzrusza = if gl > 0 then gl else nil, if wz > 0 then wz else nil
	local w = gladko(CHWYT - 0.22, CHWYT, t) * (1 - gladko(RZUT, RZUT + 0.16, t))
	if w > 0 then
		b.pilka.p, b.pilka.w = if t < RZUT then s:_wLapach(t) else s.wyrzut, w
		q.pilka = b.pilka
	else
		q.pilka = nil
	end
	b.kot:ustaw(cf * KAT(0, obr, kol), q)
	if b.od and t < 0.30 then L.przenikaj(b.kot, b.od, gladko(0, 0.30, t)) end -- z pozy, w której skończył skill
end
-- środek piłki aż do lądowania i jak daleko jest w locie (0–1)
function O:_tor(t)
	local s = self
	local na, cel = s.B1 + Y * RP, s.C + Y * (0.5 * SRED)
	if not s.bram then -- jeden łuk z miejsca, w którym leży
		local x = clamp((t - POCZ) / (LAD - POCZ), 0, 1)
		return s.B:Lerp(cel, x) + Y * (4 * x * (1 - x) * 3.2), x
	elseif t <= RZUT then
		return s:_wLapach(t), 0
	elseif t < ODB then
		local x = (t - RZUT) / (ODB - RZUT)
		return s.wyrzut:Lerp(na, x) + Y * (4 * x * (1 - x) * 2.6), 0.78 * x
	end
	local x = min(1, (t - ODB) / (LAD - ODB))
	return na:Lerp(cel, x) + Y * (4 * x * (1 - x) * 1.1), mix(0.78, 1, x)
end

---------------------------------------------------------------- budowa
local function zbuduj(s)
	local dom = s.dom
	local function model(id)
		local w, st = {}, {}
		for _, k in Zwierzaki.dane(id).kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
		for _, x in Siatka.wzor(Zwierzaki.dane(id), "zwykly") do
			local m = x.m:Clone()
			m.Name, m.Transparency, m.Parent = x.kosc, 1, dom
			w[x.kosc] = { m = m, b = m.Size, st = st[x.kosc] }
		end
		return w, st
	end
	s.kaps, s.kst = model("kapsula_" .. s.strefa)
	s.pilka = kopia(s, "pilka", BIEL)
	s.kula = model("orb")
	for _, c in s.kula do c.m.TextureID = "" end -- bez spoin: przez bańkę ma być widać sylwetki
	s.zar = s.kaps.Zar -- światło w środku kapsuły
	s.zar.m.TextureID, s.zar.m.Material, s.zar.m.Color = "", NEON, s.nic -- z obrazkiem spoin barwa części nie działa
	E.pule(s)
	s.syl, s.skS = {}, {}
	for _, id in s.losowe do
		if s.po then return end
		s.syl[id] = Zwierzaki.sama(id)
		s.syl[id].znak.Transparency = 1 -- pytajnik jest jeden, wspólny, nad sylwetką
		local d = Zwierzaki.dane(id)
		s.skS[id] = min(SYLW / d.wys, 1.62 / d.r) -- wszystkie podobnie duże
	end
	local z = Siatka.wzor(Zwierzaki.dane("znak"), "zwykly")[1].m:Clone()
	z.Name, z.Material, z.Color, z.Transparency, z.Parent = "Pytajnik", NEON, RGB(236, 234, 246), 1, dom
	z.TextureID = "" -- z obrazkiem spoin barwa części nie działa, a obrys ma być ciemny
	s.znak = { m = z, b = z.Size, obrys = {} }
	for i = 1, 4 do -- ciemny obrys z czterech kopii: biały pytajnik ma być czytelny na jasnej bańce i na niebie
		local o = z:Clone()
		o.Name, o.Material, o.Color, o.Parent = "PytajnikObrys", GLADKI, RGB(36, 26, 78), dom
		s.znak.obrys[i] = o
	end
	if s.po then return end -- usunięte w trakcie budowy: nic nie może zostać w Lighting ani w Workspace
	if MOC[s.klasa].noc > 0 or #s.wzrost > 1 then
		s.cc = Instance.new("ColorCorrectionEffect")
		s.cc.Name, s.cc.Enabled, s.cc.Parent = "SwiatloOtwierania", false, Lighting
	end
	dom.Parent = workspace
	s.gotowe = true
end

function O.graj(a)
	local w = a.wynik
	local s = setmetatable({ t = 0, wynik = w, napis = a.napis or function() end, dom = Instance.new("Folder"), z = (os.clock() * 7.13) % 50, nrKroku = 0, czeka = 0, brak = 0, zegar = 0, licznik = {}, napisane = {}, c = {}, ruch = {} }, O)
	s.dom.Name = "Otwieranie"
	s.strefa = Wzory.kraina(w)
	s.dane = Zwierzaki.dane(w.id)
	s.klasa = clamp(Wzory.klasa(w.id, w.wariant, w.rozmiar), 1, NAJ)
	s.rO, s.nrW = ORB, 0
	s.nic = S.E(E.NIC)
	s.KOL = {} -- barwy klas, przez które orb przejdzie
	for k = 1, s.klasa do s.KOL[k] = E.barwy(k) end
	s.pylN = S.E(E.PYL[s.strefa] or E.PYL.trawa)
	s.losowe = {} -- legenda i mythic migają wśród sylwetek tylko wtedy, gdy orb na to pozwala: przy słabszym na pewno ich nie ma
	for _, p in Katalog.PETY do
		if p.strefa == s.strefa and (p.id == w.id or Katalog.RZADKOSCI[p.rzadkosc].nr <= max(4, s.klasa)) then table.insert(s.losowe, p.id) end
	end
	if not Katalog.wg.PETY[w.id].strefa then table.insert(s.losowe, w.id) end -- sekretny jest z każdej krainy; miga tylko wtedy, gdy naprawdę wypadł
	osCzasu(s, w)
	local kam = a.kamera
	kam = if typeof(kam) == "Instance" then kam.CFrame elseif typeof(kam) == "CFrame" then kam else workspace.CurrentCamera.CFrame
	s.fov0 = if typeof(a.kamera) == "Instance" then a.kamera.FieldOfView else 50
	ulozenie(s, a, kam)
	s.powrot = a.powrot
	if not s.bram then s.t = POCZ end
	s.t0 = s.t
	chwile(s)
	task.spawn(function()
		zbuduj(s)
		if s.po then s:usun() end
	end)
	task.spawn(function() -- właściwy zwierzak buduje się, gdy kapsuła się trzęsie
		local z = Zwierzaki.nowy(w.id, w.wariant, 1)
		if s.po or s.bezPeta then return z:usun() end
		s.pet = z
		if not s.W0 then return end
		z = Zwierzaki.nowy(w.id, "zwykly", 1) -- w zwykłych barwach, zanim przejdzie po nim fala koloru; gdy nie zdąży, wariant widać od razu
		if s.po or s.t >= s.ODS then return z:usun() end
		z.ziarno = s.pet.ziarno -- ten sam ruch co do klatki
		s.petZ = z
	end)
	return s
end
function O:usun() -- można wołać wiele razy i w dowolnej chwili, także w trakcie budowy
	self.po = true
	if self.cc then self.cc:Destroy() end
	for _, z in self.syl or {} do z:usun() end
	if self.pet then self.pet:usun() end
	if self.petZ then self.petZ:usun() end
	self.cc, self.pet, self.petZ = nil, nil, nil
	if self.syl then table.clear(self.syl) end
	self.dom:Destroy()
end
function O:przyspiesz(poczatek) -- reszta w ok. 1,6 s: krótko do wyniku, a lądowanie, wielkość i wariant widać po kolei; true: tylko początek, piłka zaraz ląduje
	if poczatek then self.szybkoP = true else self.szybko = true end
end

---------------------------------------------------------------- kapsuła
local function drgania(q, sila, tlum, czest) -- tłumiona sprężyna od chwili uderzenia
	return if q > 0 then sila * exp(-tlum * q) * cos(q * czest) else 0
end
function O:_kapsula(t, c)
	local s, st = self, self.kst
	local k = mix(2 * RP, SRED, gladko(if s.bram then ODB else POCZ + 0.10, LAD + 0.03, t))
	local sk = t - (if s.bram then SKIN else POCZ + 0.06) -- ile czasu minęło od zmiany piłki w kulę krainy
	-- lot: obrót w przód (w kierunku lotu), lądowanie przodem do widza; potem jedno niskie odbicie
	local px, x = s:_tor(t)
	local lot = (s.C - (s.wyrzut or s.B)) * PLASKO
	local os = Y:Cross(lot.Unit)
	local rot = s.przod
	if t < LAD then
		-- jeden pełny obrót: kula krainy jest w łapach wiekiem do góry i tak samo ląduje, a w locie zdąży się pokazać
		rot = CFrame.fromAxisAngle(os, -TAU * (1 - x) ^ 1.3) * (if sk < 0 then s.obrB else s.przod)
		if s.bram then rot *= KAT(0.35 * gladko(CHWYT, GORA, t) * (1 - gladko(RZUT, RZUT + 0.20, t)), 0, 0) end
	end
	local wys = px.Y - s.y
	local e = t - LAD
	if e > 0 then
		local q = e / 0.20
		wys = 0.5 * k + (if q < 1 then 4 * q * (1 - q) * 0.34 else 0)
	end
	local eo = t - ODB -- spłaszcza się także przy odbiciu, a w locie wydłuża
	local zgn = if e > 0 then 0.24 * exp(-16 * e) + (if e > 0.20 then 0.12 * exp(-9 * (e - 0.20)) * cos((e - 0.20) * 24) else 0)
		elseif s.bram and eo > 0 then 0.26 * exp(-18 * eo)
		elseif s.bram and t <= RZUT then 0
		else -0.10 * sin(pi * min(1, x / 0.78))
	-- szarpnięcia: środek kuli jedzie o kąt × promień, więc punkt styku nie ślizga się po ziemi; od drugiego kapsuła jeszcze podskakuje
	local kat, szp, moc, nr, hop = kiwa(s, t)
	wys += hop
	for i, w in WST do zgn += drgania(t - w[1] - 0.62 * w[2], 0.05 + 0.05 * i, 13, 26) end
	local M = CFrame.fromAxisAngle(s.F, -kat) * KAT(0, 0.18 * kat, 0)
	-- cisza: przysiada coraz niżej; skobel puszcza, wieko odskakuje z przestrzeleniem, a potem miska drga przy każdym awansie orbu
	local od = t - OTW
	zgn += 0.23 * gladko(CISZA, OTW - 0.03, t) * (1 - gladko(OTW - 0.01, OTW + 0.05, t))
	zgn -= drgania(od, 0.24, 7, 18)
	for i = 2, s.klasa do zgn += drgania(t - s.AW[i], 0.03 + 0.025 * i, 9, 24) end
	-- koniec: nadyma się i znika w obłoczku, żeby zwierzak miał miejsce
	local zn = t - s.ZNIK
	local skz = if zn <= 0 then 1 else max(0, (1 + 0.11 * clamp(zn / 0.08, 0, 1)) * (1 - gladko(0.06, 0.22, zn)))
	k *= skz
	if zn > 0 then wys = 0.5 * k end
	local sy = V3(1 + zgn * 0.5, 1 - zgn, 1 + zgn * 0.5)
	local srodek = V3(px.X, s.y + wys - 0.5 * k * zgn, px.Z) + s.R * (kat * 0.5 * k)
	local G = CF(srodek) * M * rot
	local jest = skz > 0.02
	local function daj(n, cf, sk2)
		local x2 = s.kaps[n]
		krycie(x2.m, if jest and sk2 > 0.01 then 0 else 1)
		if not jest or sk2 <= 0.01 then return end
		x2.m.CFrame = cf
		rozmiar(x2, sy * (k * sk2))
	end
	-- zwykła piłka aż do rozbłysku: trochę się ściska, a kula krainy wyskakuje z niej z lekkim przestrzeleniem
	krycie(s.pilka.m, if sk < 0 then 0 else 1)
	if sk < 0 then
		s.pilka.m.CFrame = G
		rozmiar(s.pilka, sy * (k * (1 - 0.14 * gladko(-0.10, 0, sk))))
	end
	local kula = if sk < 0 then 0 elseif sk < 0.30 then 1 + 0.20 * exp(-9 * sk) * cos(sk * 21) else 1
	local function staw(a, b) return CF((st[b] - st[a]) * sy * k) end
	-- złote krawędzie zjeżdżają z biegunów i zatrzaskują się na równiku
	local u = clamp((t - ZAT + 0.24) / 0.24, 0, 1)
	local kr = (1 + 0.42 * (1 - u) ^ 2) * gladko(0, 0.18, u)
	local zj = 0.42 * (1 - u) ^ 1.6 * k
	local wieko = szp + (if od > 0 then 1.95 * (1 - exp(-7.5 * od) * cos(od * 12)) else 0)
	local Z = G * staw("Dol", "Gora") * KAT(wieko, 0, 0)
	daj("Dol", G, kula)
	daj("KrawD", G * CF(0, -zj, 0), kr)
	daj("Gora", if kula == 1 then Z else G * CF((st.Gora - st.Dol) * sy * (k * kula)), kula)
	local ZK = Z * staw("Gora", "KrawG")
	daj("KrawG", ZK * CF(0, zj, 0), kr)
	-- uszy wyskakują przy zatrzasku i potem spóźniają się za ruchem
	local uu = clamp((t - ZAT + 0.03) / 0.22, 0, 1)
	local ee = max(0, e)
	daj("Uszy", ZK * KAT(0.10 * exp(-8 * ee) * sin(ee * 26), 0, -0.10 * kat), if uu <= 0 then 0 else mix(0.62, 1, sprezyscie(uu)))
	-- skobel opada na dolną krawędź, przy szarpnięciach podzwania, na końcu odskakuje do góry
	local v = clamp((t - ZAT) / 0.16, 0, 1)
	local za, ez = t - ZAM, max(0, t - ZAT - 0.16)
	local skb = max(0, 1.9 * (1 - wyjscie(v, 2)) - 0.10 * exp(-9 * ez) * sin(ez * 34)) + 0.35 * abs(kat) + (if za > 0 then 2.5 * (1 - exp(-13 * za) * cos(za * 16)) else 0)
	daj("Skobel", Z * staw("Gora", "Skobel") * KAT(skb, 0, 0), if v <= 0 then 0 else sprezyscie(min(1, v * 1.6)))
	-- światło w środku: w szparze pod wiekiem, po otwarciu na dnie miski, w barwie klasy, na której stoi orb
	local sw = if od > 0 then (0.35 + 0.13 * c.k) * (1 - 0.6 * gladko(0.4, 1.3, t - s.AW[c.k])) * skz else moc
	krycie(s.zar.m, if sw > 0.02 and jest then 1 - min(0.95, sw) else 1)
	barwa(s.zar.m, if od > 0 then c.B.neon else s.nic)
	local gr = if od > 0 then 0.03 * k else (0.05 + 0.5 * sin(szp)) * k
	s.zar.m.Size = s.zar.b * V3(k, gr / 0.05, k)
	s.zar.m.CFrame = if od > 0 then G * CF(0, -0.055 * k * sy.Y, 0) else G * CF(0, 0.5 * gr - 0.02 * k, 0) * KAT(0.5 * szp, 0, 0)
	c.G, c.kk, c.sy, c.mocS, c.nrS, c.skz = G, k, sy, moc, nr, skz
	c.cisza = gladko(CISZA, CISZA + 0.16, t)
	c.wsys = (t - CISZA + 0.04) / (ZAM - CISZA - 0.02)
	E.pekniecia(s, c, G, ZK)
	-- pasek światła w szczelinie, przechyla się razem z kapsułą; po trzecim szarpnięciu zostaje cienka linia
	local a = if od < 0 then moc else 0
	if nr == 3 and od < 0 then a = max(a, 0.34 * gladko(WST[3][1], WST[3][1] + 0.2, t) * (1 - 0.8 * c.cisza)) end
	krycie(s.szpara.m, if a > 0.02 then 1 - 0.9 * a else 1)
	if a > 0.02 then
		local d = CFrame.fromAxisAngle(s.F, -kat) * s.R
		local g2 = 0.05 + 0.10 * a
		s.szpara.m.Size = s.szpara.b * V3(0.47 * k, g2, g2)
		s.szpara.m.CFrame = CFrame.fromMatrix(G.Position + s.F * (0.50 * k) + Y * (0.02 * k), d, s.F:Cross(d))
	end
end

---------------------------------------------------------------- orb
function O:_stopien(t) -- na której klasie stoi teraz orb
	local k = 1
	for i = 2, self.klasa do if t >= self.AW[i] then k = i end end
	return k
end
function O:_chowa(t) -- na czas kociego oka orb kuli się i wskakuje do miski (0–1)
	return gladko(self.OKO - 0.04, self.OKO + 0.20, t) * (1 - gladko(self.WYL - 0.16, self.WYL, t))
end
function O:_promien(t, k) -- wielkość orbu: z każdym awansem trochę większy, przed uderzeniem kurczy się, po nim wyskakuje; na czas zatrzymania klatki stoi w największym
	local s = self
	local w = 1 + 0.035 * sin((t - ORBT) * 9)
	for i = 2, s.klasa do
		local a = s.AW[i]
		if t < a then
			w *= 1 - 0.12 * gladko(a - 0.14, a, t)
			break
		end
		w *= 1 + drgania(max(1e-4, t - a - stop(i)), 0.20 + 0.035 * min(i, 6), 7, 17)
	end
	if s.MR[k + 1] then w *= 1 + (if k == 5 then 0.22 else 0.12) * gladko(s.MR[k + 1], s.AW[k + 1] - 0.14, t) end
	if s.OKO then w *= 1 - 0.62 * s:_chowa(t) end
	return s.rO * (0.86 + 0.04 * k + (if k >= 6 then 0.42 + 0.05 * (k - 6) else 0)) * w * mix(0.30, 1, sprezyscie(clamp((t - ORBT) / 0.34, 0, 1)))
end
function O:_orb(t) -- wypływa z miski, wisi nad kapsułą i podskakuje przy awansach, potem łukiem siada na ziemi
	local s, r = self, self.rO
	local a = s.C + Y * (0.42 * SRED)
	local h = s.C + s.F * 0.55 + Y * (0.62 * SRED + 1.35 + r)
	local b = s.Q + Y * BANKA
	local w = wyjscie(clamp((t - ORBT) / 0.36, 0, 1), 3)
	local p = a:Lerp(h, w) + Y * (0.09 * sin((t - ORBT) * 6) * w)
	for i = 2, s.klasa do
		local q = t - s.AW[i]
		p += Y * ((0.10 + 0.05 * min(i, 6)) * sin(pi * clamp((q - stop(i)) / 0.34, 0, 1)) - 0.16 * gladko(-0.14, 0, q) * (1 - gladko(0, 0.10, q)))
	end
	for i = 6, min(7, s.klasa) do p += Y * (0.35 * gladko(s.MR[i], s.AW[i] - 0.1, t)) end
	if s.OKO then p -= Y * (2.25 * s:_chowa(t)) end
	local x = clamp((t - s.WYL) / (s.SPAD - s.WYL), 0, 1)
	if x > 0 then p = p:Lerp(b, x * x * (1.6 - 0.6 * x)) + Y * (6 * x * (1 - x) * (1 - 0.3 * x)) end
	return p
end
function O:_odlot(t) -- mały orb z miejsca zwierzaka do zagrody: w górę, potem coraz szybciej w +Z boiska
	local s = self
	local x = clamp((t - s.KY - 0.16) / (s.KON - s.KY - 0.18), 0, 1)
	local a = s.Q2 + Y * (0.5 * s.wysK)
	local z = Boisko.CF:VectorToWorldSpace(Vector3.zAxis)
	return a + Y * (3.2 * wyjscie(x, 2) + 9 * x ^ 2.2) + z * (3 * x + 44 * x ^ 2.6), x
end
function O:_kula(t, c) -- orb, bańka, na końcu mały orb do zagrody
	local s, eo = self, c.eo
	local op, ore, okr, wid, leci = nil, 0, 0, 1, nil -- miejsce, promień, przezroczystość, widoczność dodatków, tor ogona
	local RB = BANKA
	if t >= ORBT and t < s.SPAD then
		op, leci = s:_orb(t), function(q) return s:_orb(q) end
		ore = s:_promien(t, c.k)
		local a = c.zb and s.AW[c.zb]
		if a then -- drży coraz mocniej, tuż przed uderzeniem zastyga
			op += c.bok * (0.07 * gladko(s.MR[c.zb] + 0.1, a - 0.2, t) * (1 - gladko(a - 0.14, a - 0.08, t)) * sin(s.zegar * 61))
		end
	elseif t >= s.SPAD and eo < 0.08 then
		local q = clamp((t - s.SPAD) / 0.22, 0, 1)
		ore = mix(s.rO, RB, sprezyscie(q)) * (1 + 0.05 * exp(-10 * c.ek) - 0.07 * c.napiecie + (if eo > 0 then 0.09 + 1.6 * eo else 0))
		op = s.Q + Y * max(ore, RB) + s.R * (0.05 * c.napiecie * sin(c.zg * 68))
		okr, wid = mix(0, 0.78, gladko(0, 0.8, q)), 1 - gladko(0, 0.6, q)
		if eo > 0 then okr = mix(okr, 1, eo / 0.08) end
	elseif s.bezPeta and eo >= 0 and t < s.KY + 0.16 then -- model się nie zbudował: zamiast zwierzaka orb jego klasy
		op, ore = c.Qt + Y * (0.5 * c.wys + 0.15 * sin(c.zg * 3)), s.rO * 1.3 * sprezyscie(clamp(eo / 0.25, 0, 1))
	elseif t >= s.KY + 0.16 and t < s.KON then
		local x
		op, x = s:_odlot(t)
		leci = function(q) return (s:_odlot(q)) end
		ore = (0.28 + 0.10 * s.kk) * sprezyscie(clamp((t - s.KY - 0.16) / 0.14, 0, 1)) * (1 - gladko(0.86, 1, x))
	end
	-- barwa: klasa 1 to matowa kulka, reszta świeci; przed MYTHIC spod złotej skorupy wychodzi różowe światło, przed DIVINE orb bieleje, przed SECRET spod czarnej wychodzi złote
	local nowa = if c.zb then min(1, c.peka * 1.4) else 0
	if s.kulaK ~= c.k then
		s.kulaK = c.k
		local mat = if c.k == 1 then GLADKI else NEON
		s.kula.Kula.m.Material, s.kula.Lapka.m.Material, s.kula.Blik.m.Material = mat, mat, mat
		s.kula.Lapka.m.Color, s.kula.Blik.m.Color = c.B.lapka, c.B.blik
	end
	local kk = if c.k < 8 then c.B.kula:Lerp(BIEL, 0.45 * min(1, c.mrok)) else c.B.kula -- w ciemności jaśnieje
	barwa(s.kula.Kula.m, if nowa > 0 then kk:Lerp(s.KOL[c.zb].srodek, nowa) else kk)
	for n, x in s.kula do
		local kr = if op and ore > 0.02 then (if n == "Lapka" then 1 - (1 - okr) * wid elseif n == "Blik" then 1 - (1 - okr) * (0.45 + 0.55 * wid) else okr) else 1
		krycie(x.m, kr)
		if kr < 1 then
			rozmiar(x, 2 * ore * (if nowa > 0 and c.zb ~= 7 then 0.9 else 1))
			x.m.CFrame = CFrame.lookAt(op, c.kamP) * KAT(0, 0, 0.12 * sin(c.zg * 2.3)) -- przodem do kamery, lekko się kołysze
		end
	end
	c.op, c.ore, c.leci, c.RB = op, ore, leci, RB
end

---------------------------------------------------------------- bańka: bęben z sylwetkami i pytajnik
function O:_beben(t) -- na której sylwetce stoi bęben (ułamek: między dwiema)
	local s = self
	local n = #s.kroki
	if t < s.LK then return klucze(s.BEB, t, 2) end
	return n - 0.5 + 0.5 * sprezyscie(min(1, (t - s.LK) / 0.24)) -- przeskok z wyczuwalnym trzaskiem
end
function O:_sylwetki(t, c)
	local s, zg = self, c.zg
	local widac = c.widac
	table.clear(widac)
	local wejZ = 0
	if t >= s.SPAD and c.eo < 0 then
		local p = s:_beben(t)
		wejZ = sprezyscie(clamp((t - s.SPAD - 0.04) / 0.22, 0, 1))
		local pod = if c.krok then exp(-11 * c.ek) else 0
		local ostatni = c.nr == #s.kroki
		local dr = c.napiecie * 0.05
		for i = max(1, floor(p)), min(#s.kroki, floor(p) + 1) do
			local d = i - p
			local sk = max(0, cos(d * pi / 2)) ^ 0.75 * wejZ
			local id = s.kroki[i].id
			if sk < 0.06 or widac[id] then continue end
			widac[id] = true
			local z = s.syl[id]
			z:rozmiar(s.skS[id] * sk * (1 + (if ostatni then 0.20 * pod else 0) - 0.10 * c.napiecie))
			local a = d * 1.3
			z:ustaw(CF(s.Q + s.R * (1.72 * sin(a) + dr * sin(zg * 71)) - s.F * (1.3 * (1 - cos(a))) + Y * (0.12 + (if ostatni then 0.32 * pod else 0))) * s.przod * KAT(0, -0.25 + 0.9 * a, dr * 0.8 * sin(zg * 63)), { t = zg, oko = c.kamP })
		end
		local znak = if c.nr % 2 == 0 then 1 else -1
		local k = PYT * wejZ * (1 + (if ostatni then 0.26 else 0.12) * pod + 0.10 * c.napiecie)
		local q = s.Q + Y * (0.12 + SYLW + 0.5 * PYT + 0.12 * pod + 0.04 * sin(zg * 3.4)) - s.R * (dr * sin(zg * 71))
		s.znak.m.Size = s.znak.b * max(0.05, k)
		local doK = ((c.kamP - q) * PLASKO).Unit
		q += doK * (BANKA + 0.15) -- przed bańką: nic go nie barwi ani nie rozjaśnia
		local cf = CFrame.lookAlong(q, doK) * KAT(0, 0, 0.09 * sin(zg * 2.6) + 0.14 * pod * znak)
		s.znak.m.CFrame = cf
		for i, o in s.znak.obrys do
			o.Size = s.znak.m.Size
			o.CFrame = cf * CF(0.075 * k * (if i <= 2 then 1 else -1), 0.075 * k * (if i % 2 == 0 then 1 else -1), 0.12)
		end
	end
	krycie(s.znak.m, if wejZ > 0.02 then 0 else 1)
	for _, o in s.znak.obrys do krycie(o, if wejZ > 0.02 then 0 else 1) end
	for id, z in s.syl do
		local jest = widac[id] == true
		if (s.widS[id] == true) ~= jest then
			s.widS[id] = jest
			z:pokaz(jest, s.dom)
		end
	end
end

---------------------------------------------------------------- zwierzak
-- WŁASNY RUCH RADOŚCI: u sekund od początku → wysokość, w bok, obrót, zadarcie nosa, przechył. Wszystko zaczyna się i kończy w zerze (mnoży to _ruch).
local RADOSC = {
	hopki = function(u) return 0.50 * abs(sin(pi * u / 0.34)), 0, 0.16 * sin(pi * u / 0.34), 0, 0.10 * sin(pi * u / 0.34) end,
	taniec = function(u) return 0.14 * abs(sin(TAU * u / 0.60)), 0.26 * sin(TAU * u / 0.60), 0.20 * sin(TAU * u / 0.60), 0, 0.20 * sin(TAU * u / 0.60) end,
	fikolek = function(u)
		local x = clamp((u % 0.98) / 0.60, 0, 1)
		return 1.05 * sin(pi * x), 0, 0, TAU * gladko(0.05, 0.95, x), 0
	end,
	deba = function(u) -- staje dęba i tupie
		local x = (u % 0.56) / 0.56
		return 0.06 * sin(pi * x), 0, 0.10 * sin(TAU * u / 1.12), 0.40 * sin(pi * min(1, x / 0.75)) ^ 1.5, 0
	end,
	lata = function(u) return 0.60 * wyjscie(min(1, u / 0.35), 2) + 0.16 * sin(TAU * u / 0.72), 0.16 * sin(TAU * u / 1.1), 0.24 * sin(TAU * u / 1.1), 0.08 * sin(TAU * u / 0.72), 0.10 * sin(TAU * u / 1.1) end,
	goni = function(u) -- goni własny ogon
		local x = clamp((u % 0.90) / 0.62, 0, 1)
		return 0.16 * abs(sin(TAU * x)), 0, TAU * gladko(0, 1, x), 0, -0.14 * sin(pi * x)
	end,
	dumny = function(u) return 0.05 * abs(sin(TAU * u / 0.8)), 0, 0.42 * sin(TAU * u / 1.6), 0.13 * min(1, u / 0.2), 0 end,
}
local RUCH = {
	krolik = "hopki", kaczka = "taniec", lis = "goni", jelen = "deba", jez = "fikolek", fenek = "hopki", skarabeusz = "lata", sfinks = "dumny", mis = "taniec", chomik = "hopki", owca = "hopki", smoczek = "lata",
	krab = "taniec", foka = "fikolek", osmiornica = "taniec", rekin = "goni", wieloryb = "lata", salamandra = "goni", nietoperz = "lata", byk = "deba", feniksik = "lata", cerber = "deba",
	ufoludek = "hopki", robopies = "fikolek", meduza = "lata", jednorozec = "deba", tygrys = "deba",
}
local function skala(s, t) -- wielkość zwierzaka po odsłonięciu
	if s.maly then
		if t < s.PYK then return K0 * (1 + 0.20 * gladko(s.NAD, s.PYK - 0.04, t)) end
		return mix(1.20 * K0, s.kk, sprezyscie(min(1, (t - s.PYK) / 0.18)))
	end
	local k = K0
	for _, w in s.wzrost do -- rośnie w powietrzu, szarpnięcie po szarpnięciu
		if t < w.z then break end
		local od = w.g + 0.08
		local krok = (w.u - SPADA - od) / w.skoki
		for i = 1, w.skoki do
			local t0 = od + krok * (i - 1)
			if t > t0 then k = mix(k, mix(w.k0, w.k, i / w.skoki), sprezyscie(min(1, (t - t0) / min(0.19, krok)))) end
		end
		if w.nr >= 5 then k *= 1 - 0.07 * (w.nr - 4) * gladko(w.z, w.g - 0.04, t) * (1 - gladko(w.g, w.g + 0.08, t)) end -- przed największymi najpierw się kuli
	end
	return k
end
function O:_kiedyP(x) return self.RAD + 0.06 + (x - self.popOd) / self.popV end -- sekunda popisu → sekunda sceny
function O:_sila(t) -- → jak daleko i wysoko (większy oszczędniej, żeby nie wyjść z kadru), wejście i wyjście z popisu (0–1)
	local s = self
	if s.KONF then return 1, 1 end -- akt sekretnego sam zaczyna się i kończy w zerze
	return if s.kk > 5 then 0.55 elseif s.kk > K0 then 0.75 else 1, (1 - gladko(s.KY - 0.22, s.KY - 0.06, t)) * (if s.popOd > 0 then gladko(0, 0.10, t - s.RAD - 0.06) else 1)
end
function O:_popis(t) -- → stan popisu albo nil (czysta funkcja czasu, więc czytają ją też kamera i smugi); w studach: X w bok, Z do widza, H w górę
	local s, p = self, self.stanP
	local u = if s.pop then s.popOd + (t - s.RAD - 0.06) * s.popV else -1
	if u <= 0 or t < s.RAD + 0.06 or t > s.KY + 0.24 then return nil end
	if not p then
		p = { K = {} }
		s.stanP = p
	end
	p.x, p.z, p.y, p.obr, p.poch, p.prz, p.g, p.os, p.srodek, p.rad, p.lot = 0, 0, 0, 0, 0, 0, 0, 0.45, false, 0.5, 0
	p.twarz, p.oczy, p.odj, p.kc, p.fov, p.razy = 0, 0, 0, 0, 0, 1
	table.clear(p.K)
	s.pop.f(u, p, p.K)
	if s.KONF then p.twarz = gladko(0, 0.22, u) * (1 - gladko(s.pop.dl - 0.30, s.pop.dl, u)) end
	local k, a, b = skala(s, t), s:_sila(t)
	a *= b
	p.u, p.a, p.X, p.Z, p.H = u, b, p.x * a * k, p.z * a * k, p.y * a * k ^ (if s.KONF then 1 else 0.75)
	return p
end
function O:_trop(u) -- gdzie na ziemi (Y: z wysokością) stał zwierzak w sekundzie u popisu
	local s = self
	local p = s:_popis(max(s:_kiedyP(u), s.RAD + 0.061))
	return if p then s.Q2 + s.R * p.X + s.F * p.Z + Y * p.H else s.Q2
end
-- → w.y wysokość, w.dx w bok, w.obr obrót, w.poch zadarcie nosa, w.prz przechył, w.g zgniecenie (+ płaski, − wydłużony), w.rad radość, w.srodek: pochylenie kręci wokół środka
function O:_ruch(t)
	local s, w = self, self.ruch
	local e = t - s.ODS
	w.y, w.dx, w.obr, w.poch, w.prz, w.g, w.rad, w.srodek, w.dz, w.os, w.lot, w.K = 0, 0, 0, 0, 0, 0, 0, false, 0, 0.45, 0, nil
	local kl = s.klasa
	local x1 = e / (s.L1 - s.ODS)
	if x1 < 1 then
		w.y, w.g = 2.5 * (1 - x1 * x1), -0.22 * x1
	else
		w.g = drgania(max(1e-4, t - s.L1 - stop(kl)), 0.40, 13, 21) -- zatrzymanie klatki: chwilę stoi zgnieciony
	end
	w.rad = 0.8 * (1 - gladko(0.2, 0.5, e))
	if s.maly and t > s.NAD then
		local q = t - s.PYK
		if q < 0 then -- wstrzymuje oddech i pęcznieje na boki, coraz mocniej się kiwa
			local n = gladko(s.NAD, s.PYK - 0.04, t)
			w.g += 0.16 * n
			w.prz, w.dx = 0.09 * n * sin(s.zegar * 34), 0.05 * n * sin(s.zegar * 41)
		else -- „pyk”: wyskakuje jak korek i dwa razy się odbija
			local a, b2, c2 = q / 0.30, (q - 0.30) / 0.20, (q - 0.50) / 0.12
			w.y = if a < 1 then 4 * a * (1 - a) * 1.25 elseif b2 < 1 then 4 * b2 * (1 - b2) * 0.50 elseif c2 < 1 then 4 * c2 * (1 - c2) * 0.16 else 0
			w.obr = 2 * TAU * gladko(0, 1, a)
			w.g = -0.18 * (1 - gladko(0.12, 0.30, q)) + drgania(q - 0.30, 0.40, 16, 24) + drgania(q - 0.50, 0.24, 14, 24) + drgania(q - 0.62, 0.12, 12, 24)
			w.rad = 1 - gladko(0.6, 0.9, q)
		end
	end
	for _, x in s.wzrost do
		if t <= x.z then break end
		local n, tf = x.nr, x.u - SPADA
		local nab = gladko(x.z, x.z + 0.65 * (x.g - x.z), t) * (1 - gladko(x.g, x.g + 0.07, t))
		w.g += min(0.42, 0.24 + 0.04 * n) * nab -- przysiad; drży coraz mocniej, aż puści
		local dr = nab * clamp((t - x.z) / (x.g - x.z), 0, 1)
		w.dx += min(0.07, 0.02 + 0.013 * n) * x.k0 * dr * sin(s.zegar * 57)
		w.prz += min(0.06, 0.015 + 0.010 * n) * dr * sin(s.zegar * 49)
		if t > x.g and t < x.u then
			local H = (0.60 + 0.42 * x.k) * (if n == 4 then 1.35 else 1)
			local v = (t - x.g) / (tf - x.g)
			w.y = if t < tf then H * wyjscie(v, 2.6) else H * (1 - ((t - tf) / SPADA) ^ 2)
			w.g = if t < tf then -0.16 * (1 - gladko(x.g + 0.05, x.g + 0.22, t)) else -min(0.28, 0.16 + 0.03 * n) * (t - tf) / SPADA
			local krok = (tf - x.g - 0.08) / x.skoki
			for i = 1, x.skoki do w.g += drgania(t - x.g - 0.08 - krok * (i - 1), 0.12, 14, 26) end
			local obrot = gladko(x.g, tf + 0.03, t)
			if n == 1 then w.poch, w.srodek = -TAU * obrot, true -- BIG: salto
			elseif n == 2 then w.obr = 2 * TAU * obrot -- HUGE: śruba
			elseif n == 3 then w.prz += 0.10 * sin(TAU * v) * (1 - gladko(tf - 0.08, tf, t)) -- COLOSSAL: twarzą do widza, pęcznieje i kiwa się, potem spada jak kowadło
			elseif n == 4 then w.poch = 0.30 * sin(pi * min(1, v)) -- TITANIC: najwyżej ze wszystkich, zadziera nos i wali w ziemię
			elseif n == 5 then w.obr, w.prz = TAU * obrot, 0.22 * sin(TAU * v) * (1 - gladko(tf - 0.08, tf, t)) -- GALACTIC: kołysze się jak bez ciężaru
			else w.obr = 4 * TAU * obrot end -- INFINITE: wir
			w.rad = 1
		elseif t >= x.u then
			w.g = drgania(max(1e-4, t - x.u - x.stoi), min(0.50, 0.38 + 0.04 * n), max(6, 9.5 - n), max(10, 19 - 2 * n))
			w.rad = 0.8 * (1 - gladko(x.u + 0.1, x.u + 0.5, t))
		end
	end
	if s.PZ then -- skok z obrotem
		local x = (t - s.PZ) / s.PD
		w.g += (if kl > 1 then 0.22 else 0.12) * gladko(-0.20, 0, x) * (1 - gladko(0, 0.14, x))
		if x > 0 and x < 1 then
			w.y += 4 * x * (1 - x) * s.HP
			if kl > 1 then w.obr += TAU * (if kl >= 5 then 2 else 1) * gladko(0, 1, x) end
			w.g -= 0.12 * abs(1 - 2 * x)
			w.rad = 1
		end
		w.g += drgania(t - s.PZ - s.PD, 0.26, 12, 21)
	end
	local p = s:_popis(t)
	if p then
		local a = p.a
		w.y += p.H
		w.dx, w.dz, w.g = p.X, p.Z, w.g + p.g * a
		w.poch, w.prz = p.poch * a, ((p.prz + pi) % TAU - pi) * a
		w.obr += ((p.obr + pi) % TAU - pi) * a
		w.rad, w.srodek, w.os, w.lot, w.K = max(w.rad, p.rad * a), p.srodek, p.os, p.lot * a, p.K
	end
	local u = if s.pop then -1 else t - s.RAD - 0.10 -- najpierw spojrzenie w kamerę, potem taniec
	if u > 0 then
		local sila = gladko(0, 0.14, u) * (1 - gladko(s.KY - 0.22, s.KY - 0.06, t)) * (if s.kk > 5 then 0.45 elseif s.kk > K0 then 0.75 else 1)
		local y, dx, obr, poch, prz = RADOSC[RUCH[s.wynik.id] or "hopki"](u)
		w.y += y * sila * skala(s, t) ^ 0.5
		w.dx, w.poch, w.prz = dx * sila * skala(s, t), poch * (if poch > 1 then 1 else sila), prz * sila
		w.srodek = RUCH[s.wynik.id] == "fikolek"
		w.obr += obr * (if abs(obr) > 1 then 1 else sila)
		w.rad = max(w.rad, 0.85 * sila)
	end
	local kon = (t - s.KY) / 0.24 -- na końcu wybija się w górę, wiruje i maleje do zera
	if kon > 0 then
		w.y += min(2.6, 0.5 * s.wysK) * wyjscie(min(1, kon), 2)
		w.obr += TAU * kon * kon
	end
	return w
end
local function zegnij(z, K, a, twarz) -- twarz: jak bardzo głowa przestaje się rozglądać i patrzy na widza; dodatkowe obroty kości na wierzchu zwykłego ruchu; dzieci jadą za rodzicem
	local w, n = z.w, z.zgiete or {}
	z.zgiete = n
	table.clear(n) -- [kość] = nowe miejsce, tylko gdy inne niż w z.w
	local gl = w.Glowa
	if twarz > 0 then gl = gl:Lerp(CF(gl.Position) * w.Tulow.Rotation, twarz) end
	if K.Glowa or twarz > 0 then n.Glowa = gl * (if K.Glowa then CFrame.identity:Lerp(K.Glowa, a) else CFrame.identity) end
	for _, c in z.kosci do
		local r, k = n[c.r], K[c.n]
		if not r and not k then continue end
		local x = if r then r * (w[c.r]:Inverse() * w[c.n]) else w[c.n]
		n[c.n] = if k then x * (if a < 1 and c.n ~= "OgonOrbita" then CFrame.identity:Lerp(k, a) else k) else x
	end
	for i, c in z.cz do
		local x = n[c.kosc]
		if x then
			z.cf[i] = x
			z.m[i].CFrame = x
		end
	end
	z.w2 = n
end
local function gniec(z, baza, g) -- rysunkowe zgniecenie albo wydłużenie całego modelu względem łap
	local v = V3(1 + 0.42 * g, 1 - g, 1 + 0.42 * g)
	local inv = baza:Inverse()
	for i, m in z.m do
		local r = inv * z.cf[i]
		m.CFrame = baza * CF(r.Position * v) * r.Rotation
		m.Size = z.cz[i].b * (if z.oczy and table.find(z.oczy, i) then V3(v.X, v.Y * z.mrug, v.Z) else v) * z.k
	end
end
function O:_zwierzak(t, c)
	local s, eo = self, c.eo
	if not s.pet then return end
	local wid = eo >= 0 and t < s.KY + 0.24
	local fala = s.petZ ~= nil and t < s.W1 + 0.30 -- przed falą i w jej trakcie widać zwykłe barwy
	if wid then
		local w = s.ruch
		local kon = (t - s.KY) / 0.24
		local wy = if kon > 0 then (1 + 0.12 * sin(pi * min(1, kon * 2))) * (1 - gladko(0.25, 1, kon)) else 1
		local roz = max(0.02, c.kP * (0.55 + 0.45 * sprezyscie(clamp(eo / 0.18, 0, 1))) * wy)
		local baza = CF(c.Qt + s.R * w.dx + s.F * w.dz + Y * w.y) * s.przod * KAT(0, -0.14 + w.obr, 0)
		if w.srodek and w.prz ~= 0 then -- beczka: przechył też wokół środka
			local o = Y * (0.5 * s.dane.wys * roz)
			baza = baza * CF(o) * KAT(0, 0, w.prz) * CF(-o)
		else
			baza *= KAT(0, 0, w.prz)
		end
		if w.poch ~= 0 then -- przy zadarciu nosa kręci się wokół zadu, w fikołku wokół środka
			local o = if w.srodek then V3(0, 0.5 * s.dane.wys * roz, 0) else V3(0, 0, w.os * s.dane.r * roz)
			baza = baza * CF(o) * KAT(w.poch, 0, 0) * CF(-o)
		end
		local poza = s.poza or {}
		s.poza = poza
		if w.lot > 0 then baza *= CF(0, -0.5 * w.lot * roz, 0) end -- „skok” wyciąga łapy, a wysokość jest już policzona
		poza.t, poza.skok, poza.zgniot, poza.radosc, poza.patrz = c.zg, 0.5 * w.lot * roz, clamp(2 * w.g, 0, 1), w.rad, 0.14 * (1 - gladko(s.RAD - 0.1, s.RAD + 0.1, t))
		for _, z in { s.pet, if fala then s.petZ else nil } do
			z:rozmiar(roz)
			z:ustaw(baza, poza)
			if w.K then zegnij(z, w.K, s.stanP.a, s.stanP.twarz) end
			if abs(w.g) > 0.004 then
				gniec(z, baza, clamp(w.g, -0.3, 0.55))
				z.zgnieciony = true
			elseif z.zgnieciony then
				z.zgnieciony, z.r = false, nil -- zwykłe wymiary z powrotem
				z:rozmiar(roz)
			end
			if w.K and s.stanP.oczy > 0.05 and z.oczy then -- mruga wtedy, kiedy każe akt
				z.mrug = 1 - 0.92 * s.stanP.oczy
				for _, i in z.oczy do z.m[i].Size = z.cz[i].b * V3(z.k, z.k * z.mrug, z.k) end
			end
			if w.K and s.stanP.razy ~= 1 then
				local co = s.stanP.razyCo
				for i, x in z.cz do 
					if string.sub(x.kosc, 1, #co) == co then -- rośnie od stawu, więc nie odrywa się od ciała
						local m, st = z.m[i], (z.w2[x.kosc] or z.w[x.kosc]).Position
						m.Size = x.b * (z.k * s.stanP.razy)
						m.CFrame += (m.Position - st) * (s.stanP.razy - 1)
					end
				end
				z.zgnieciony = true -- w następnej klatce wrócą zwykłe wymiary
			end
		end
		if s.petZ then -- fala koloru: część po części, od łap do uszu, a każda na chwilę podskakuje
			for i, m in s.pet.m do
				local q = t - mix(s.W0, s.W1, s.rzad[i])
				krycie(m, if not fala or q >= 0 then 0 else 1)
				krycie(s.petZ.m[i], if fala and q < 0 then 0 else 1)
				if fala and q > 0 and q < 0.4 then
					m.Size *= 1 + 0.20 * exp(-9 * q)
					s.pet.zgnieciony = true
				end
			end
		end
	end
	if s.bylP ~= wid then
		s.bylP = wid
		s.pet:pokaz(wid, s.dom)
	end
	if s.petZ and s.bylZ ~= (wid and fala) then
		s.bylZ = wid and fala
		s.petZ:pokaz(s.bylZ, s.dom)
	end
end
local function rzadFali(d) -- kiedy fala koloru dochodzi do i-tej części (0–1): od najniższej
	local wys, w = {}, {}
	for _, k in d.kosci do wys[k[1]] = k[4] end
	for i, x in d.siatki do w[i] = clamp((if x.kosc == "Oczy" then wys.Glowa or wys.Oczy else wys[x.kosc]) / d.wys, 0.04, 0.90) end
	return w
end

---------------------------------------------------------------- jedna chwila
-- c: wspólna chwila sceny dla efektów: t; zg zegar (ruchy w tle idą dalej, nawet gdy scena czeka na model); kamP, bok, gora, patrz, os: kamera; k klasa, na której stoi orb, B jej barwy;
-- od, eo: czas od otwarcia i odsłonięcia; nr, krok, ek: krok losowania i czas od niego; napiecie; zb: na którą klasę (6–8) właśnie się zbiera, peka: jak daleko orb już pękł; kP wielkość, Qt miejsce, wys wysokość, sr środek
-- zwierzaka, rk: jego promień, wzlot: jak wysoko jest nad ziemią; widK: kręgi; G, kk, sy, skz: kapsuła; op, ore, leci, RB: orb i bańka; sk: czas od zmiany piłki w kulę krainy (0–1)
function O:_rysuj(t)
	local s, c = self, self.c
	local kam = s:kamera()
	L.kamera(kam.Position)
	c.t, c.zg = t, s.zegar
	c.kamP, c.bok, c.gora, c.patrz, c.os = kam.Position, kam.RightVector, kam.UpVector, kam.LookVector, kam.Rotation
	c.k = s:_stopien(t)
	c.B = s.KOL[c.k]
	c.od, c.eo = t - OTW, t - s.ODS
	c.widac = c.widac or {}
	s.widS = s.widS or {}
	s.rzad = s.rzad or rzadFali(s.dane)
	s:_bramkarz(t)
	-- który krok losowania trwa
	local nr = 0
	for i, k in s.kroki do if t >= k.t then nr = i end end
	c.nr, c.krok = nr, s.kroki[nr]
	c.ek = if c.krok then t - c.krok.t else 9
	c.kP = if c.eo > 0 then skala(s, t) else K0
	c.Qt = s.Q -- przesuwa się w locie, razem z wielkością
	if s.maly then c.Qt = s.Q:Lerp(s.Q2, gladko(s.PYK, s.PYK + 0.28, t)) end
	c.szcz, c.ziemia = nil, s.dane.r * K0 -- szczebel, który trwa albo właśnie minął; promień zwierzaka, który ostatnio wylądował
	for _, w in s.wzrost do
		if t < w.z then break end
		c.szcz = w
		c.Qt = c.Qt:Lerp(w.Q, gladko(w.g + 0.05, w.u - 0.08, t))
		if t > w.u then c.ziemia = s.dane.r * mix(w.k0, w.k, gladko(w.u, w.u + 0.16, t)) end
	end
	c.napiecie = gladko(s.LK + 0.10, s.ODS - 0.06, t)
	c.widK = gladko(s.SPAD, s.SPAD + 0.15, t) * (1 - gladko(s.KY - 0.05, s.KY + 0.22, t))
	c.zb, c.peka, c.mrok = nil, 0, 0
	for k = 6, s.klasa do
		local a, b = s.MR[k], s.AW[k]
		if t > a and t < b then
			local u = (t - a) / (b - a) * 0.81
			c.zb = k
			c.peka = (0.30 * gladko(0.20, 0.26, u) + 0.30 * gladko(0.38, 0.44, u) + 0.40 * gladko(0.54, 0.60, u)) * (1 - 0.45 * gladko(b - 0.14, b - 0.02, t))
		end
		c.mrok = max(c.mrok, (if k == 7 then 0.40 elseif k == 8 then 1.15 else 1) * gladko(a, a + 0.26, t) * (1 - gladko(b, b + 0.30, t)))
	end
	c.sk = if s.bram then (t - SKIN) / 0.34 else -1
	local w = if c.eo >= 0 then s:_ruch(t) else nil
	c.wzlot = if w then w.y else 0
	c.wys, c.rk = s.dane.wys * c.kP, s.dane.r * c.kP
	c.sr = c.Qt + Y * (0.52 * c.wys + c.wzlot)
	c.pop = if w and t < s.KY then s:_popis(t) else nil
	c.tlo = if s.KONF and t > s.RAD then clamp(s.pop.tlo(t - s.RAD - 0.06), 0, 1) else 1 -- ile zwykłych ozdób zostaje na czas aktu sekretnego
	c.widK *= c.tlo
	c.oko = if s.OKO and t > s.OKO and t < s.WYL then (t - s.OKO) / OKO else nil

	-- przygaszenie krainy: rośnie z klasą, na której stoi orb; od epickiego jeszcze raz na chwilę przed samym lądowaniem; przed MYTHIC świat gaśnie do sylwetek
	if s.cc then
		local n = 0
		for i = 2, c.k do n = mix(n, MOC[i].noc, gladko(s.AW[i] - 0.02, s.AW[i] + 0.22, t)) end
		n *= 1 - gladko(s.KY - 0.1, s.KON - 0.15, t)
		local m = c.mrok
		if s.klasa >= 4 then m = max(m, 0.42 * gladko(s.LK + 0.04, s.ODS - 0.08, t) * (1 - gladko(s.L1, s.L1 + 0.32, t))) end
		for _, w in s.wzrost do -- od HUGE świat wstrzymuje oddech przy nabieraniu; od GALACTIC zostaje noc, a przed INFINITE gaśnie wszystko
			local q = gladko(w.z, w.g, t)
			if w.nr <= 4 then m = max(m, 0.17 * (w.nr - 1) * q * (1 - gladko(w.u, w.u + 0.30, t)))
			elseif w.nr == 5 then m = max(m, 0.46 * q * (1 - 0.45 * gladko(s.BUM + 0.05, s.BUM + 0.50, t)) * (1 - gladko(s.KY - 0.1, s.KON - 0.15, t))) -- gotowy zwierzak jest jaśniejszy
			else m = max(m, mix(0.46, 0.68, q) * (if q > 0 then 1 - gladko(w.u, w.u + 0.30, t) else 0)) end
		end
		if c.oko then m = max(m, 0.85 * gladko(0, 0.16, c.oko) * (1 - gladko(0.86, 1, c.oko))) end
		if s.KONF and t > s.RAD and not s.szybko then m = max(m, s.pop.mrok(t - s.RAD - 0.06)) end
		if s.szybko and t < s.ODS then m = 0 end -- po przyspieszeniu nic nie miga
		s.cc.Enabled = n > 0.01 or m > 0.01
		s.cc.Brightness, s.cc.Contrast, s.cc.Saturation = -0.07 * n - 0.36 * m, 0.05 * n + 0.90 * m, 0.08 * n - 0.25 * m -- mocny kontrast: kraina gaśnie do sylwetek, a świecące klocki zostają jasne
		s.cc.TintColor = BIEL:Lerp(RGB(222, 216, 250), min(1, n)):Lerp(RGB(232, 222, 255), m)
	end

	s:_kapsula(t, c)
	-- piłka w łapach pulsuje neutralnym światłem
	local pu = if s.bram then gladko(GORA - 0.14, GORA + 0.08, t) * (1 - gladko(RZUT, RZUT + 0.14, t)) else 0
	local f = 0.5 - 0.5 * cos((t - GORA) * TAU / 0.36) -- niecałe trzy łagodne oddechy na sekundę
	local bl = if c.sk > 0 and c.sk < 1 then (1 - c.sk) ^ 1.5 else 0
	E.tarcza(s.blask, c.G.Position + c.patrz * 0.4, c.patrz, RP * (1.7 + 0.5 * f + 0.9 * bl), pu * (0.42 + 0.30 * f + 0.25 * bl))
	s:_kula(t, c)
	s:_sylwetki(t, c)
	s:_zwierzak(t, c)
	E.rysuj(s, c)
end

---------------------------------------------------------------- kamera: siatka → kinowe zbliżenie → odskok przed rzutem → kapsuła → orb (z awansami coraz bliżej) → bańka → zwierzak → powrót do gracza
-- Cały czas jest nad wolną murawą przed bramką, więc nie przelatuje przez siatkę, płot ani ozdoby.
function O:kino() -- czarne pasy: 0–1, nil po początku
	local s, t = self, self.t
	if not s.bram or t >= LAD then return nil end
	return gladko(0.78, 1.10, t) * (1 - gladko(ZAMACH + 0.06, RZUT + 0.02, t))
end
function O:kamera()
	local s, t = self, self.t
	local p, c, fov
	local w1 = gladko(ORBT - 0.06, ORBT + 0.40, t)
	local w2 = gladko(s.WYL - 0.10, s.SPAD + 0.22, t)
	local w3 = gladko(s.ODS - 0.02, s.ODS + 0.34, t)
	local p1, c1, f1 = kadr(s, 1, gladko(LAD, OTW, t))
	if w1 > 0 and w2 < 1 then
		local n = 0
		for i = 2, min(5, s.klasa) do n += gladko(s.AW[i] - 0.02, s.AW[i] + 0.14, t) end
		if s.MR[6] then n += 0.6 * gladko(s.MR[6], s.AW[6] - 0.1, t) end
		local odj = 0
		for i = 6, s.klasa do odj += (if i == 6 then 1 else 0.30) * gladko(s.AW[i], s.AW[i] + 0.32, t) end
		local pO, cO, fO = kadr(s, 3, n, odj)
		p1, c1, f1 = p1:Lerp(pO, w1), c1:Lerp(cO, w1), mix(f1, fO, w1)
	end
	local p2, c2 = kadr(s, 2, gladko(s.SPAD, s.ODS, t))
	local a = s.kZ1
	local p3, c3, f3, dal = a.p, a.c, a.fov, a.dal
	local function dojedz(b, x) p3, c3, f3, dal = p3:Lerp(b.p, x), c3:Lerp(b.c, x), mix(f3, b.fov, x), mix(dal, b.dal, x) end
	for _, w in s.wzrost do -- najpierw zwierzak wypełnia ekran, a dopiero uderzenie odrzuca kamerę na nowe miejsce
		if t > w.g then dojedz(w.kadr, 0.55 * gladko(w.g + 0.04, w.u - 0.10, t) + 0.45 * gladko(w.u - 0.04, w.u + 0.26, t)) end
	end
	if s.maly then dojedz(s.kZ2, gladko(s.PYK + 0.10, s.PYK + 0.60, t)) end
	p, c, fov = p1:Lerp(p2, w2):Lerp(p3, w3), c1:Lerp(c2, w2):Lerp(c3, w3), mix(mix(f1, 50, w2), f3, w3)
	c += Y * (0.9 * sin(pi * clamp((t - s.WYL) / (s.SPAD - s.WYL), 0, 1)) ^ 2) -- za orbem w powietrzu
	if s.PZ then -- za skokiem z obrotem, żeby głowa nie wjechała pod napisy
		local x = clamp((t - s.PZ) / s.PD, 0, 1)
		c += Y * (0.8 * s.HP * 4 * x * (1 - x))
	end
	local pp = s:_popis(t)
	if pp then
		c += Y * (if s.KONF then 0.78 * max(0, pp.H) + pp.kc * s.wysK else 0.55 * pp.H)
		p += if s.KONF then (p - c) * pp.odj else (p - c) * ((s.pop.odj or 0.05) * gladko(0, 0.30, pp.u - s.popOd) * (1 - gladko(s.KY - 0.42, s.KY - 0.08, t)))
	end
	local w0 = if s.bram then gladko(ZAMACH, RZUT + 0.16, t) else 1
	if w0 < 1 then
		-- siatka: patrzy na piłkę i bramkarza i wyraźnie się od nich odsuwa, żeby zbliżenie miało się od czego odbić; zbliżenie: nisko, coraz bliżej, węższy kąt
		local br = s.bram
		local mx = 0.5 * (br.k1.X + (BR:PointToObjectSpace(s.B)).X)
		local x = gladko(CHWYT + 0.10, STOI, t)
		local pa, ca = V3(br.kamX, 5.4, 18.5 + 5.0 * gladko(0.05, 0.85, t)), V3(mix(mx, RZUCA.X, x), 2.6, mix(-0.4, RZUCA.Z, x))
		local z = gladko(0.80, 1.28, t)
		local bl = 9.4 - 1.0 * gladko(1.10, ZAMACH + 0.1, t)
		local d = BR:VectorToObjectSpace((s.C + s.F * 9 - s.K2) * PLASKO).Unit
		local pb, cb = RZUCA + d * bl + V3(-0.7, 2.2, 0), RZUCA + V3(0, 5.0, 0)
		p, c = (BR * pa:Lerp(pb, z)):Lerp(p, w0), (BR * ca:Lerp(cb, z)):Lerp(c, w0)
		fov = mix(mix(50, 40, z), fov, w0)
	end
	-- drgnięcia: rzut, odbicie, lądowanie, każde szarpnięcie, otwarcie, awanse i uderzenia zwierzaka; po przyspieszeniu tylko te od zwierzaka
	local d, naj = 0, 0
	local cicho = s.szybko and t < s.ODS
	local function uderz(t0, sila, tlum)
		local e = t - t0
		if e > 0 and e < 0.7 and not cicho then d += sila * exp(-(tlum or 12) * e) * sin(e * 46) end
	end
	local function najazd(t0, stopni) if t > t0 and not cicho then naj += stopni * exp(-7 * (t - t0)) end end -- krótkie szarpnięcie obiektywu do przodu
	if s.bram then uderz(ODB, 0.05) end
	uderz(LAD, 0.06)
	for i, w in WST do uderz(w[1] + 0.05, 0.025 + 0.03 * i) end
	uderz(OTW, 0.06)
	for i = 2, s.klasa do
		uderz(s.AW[i], if i >= 6 then 0.16 + 0.02 * (i - 6) else 0.02 + 0.014 * i)
		najazd(s.AW[i], 0.6 + 0.5 * min(i, 6))
	end
	najazd(s.ODS, 0.6 + 0.35 * min(s.klasa, 6))
	uderz(s.L1, 0.03 + 0.012 * min(s.klasa, 6))
	if s.W1 and s.moc >= 4 then uderz(s.W1, 0.04 * (s.moc - 3) * s.kk ^ 0.5) end -- EMERALD i RUBY: kryształy wychodzą z ziemi
	if s.PZ and s.klasa >= 3 then uderz(s.PZ + s.PD, 0.03) end
	for _, w in s.wzrost do
		uderz(w.u, 0.03 + 0.075 * w.k, max(6.5, 9.5 - w.nr))
		local e = t - w.u
		if e > 0 then p += (p - c).Unit * (0.035 * min(w.k, 4) * dal * (exp(-4.5 * e) - exp(-24 * e))) end -- uderzenie odpycha kamerę
		if not cicho then naj += min(6, 1.0 + 1.1 * w.nr) * gladko(w.z, w.g, t) * (1 - gladko(w.g, w.g + 0.22, t)) end -- przy nabieraniu powolny najazd
	end
	if pp then for _, x in s.pop.ch do if x[3] and x[1] >= s.popOd then uderz(s:_kiedyP(x[1]), x[3] * s.kk ^ 0.6, if x[2] == "ryk" then 5 else 10) end end end
	if s.maly then naj += 1.8 * gladko(s.NAD, s.PYK, t) * (1 - gladko(s.PYK, s.PYK + 0.12, t)) end
	if s.KONF and pp and not s.szybko then naj += pp.fov end
	if s.OKO and not cicho then -- kocie oko: kamera wolno odjeżdża i patrzy wyżej
		local w = gladko(s.OKO - 0.05, s.OKO + 0.30, t) * (1 - gladko(s.WYL - 0.15, s.WYL + 0.15, t))
		c += Y * (1.35 * w)
		p += (p - c) * (0.10 * w)
	end
	fov -= naj
	local cf = CFrame.lookAt(p + Y * d + s.R * (0.4 * d), c + Y * (0.6 * d))
	local od = if s.ciecie then 1 else gladko(s.t0, s.t0 + 0.72, t)
	if od < 1 then cf, fov = s.kam0:Lerp(cf, od), mix(s.fov0, fov, od) end
	local wr = if s.powrot then gladko(s.KY + 0.06, s.KON, t) else 0
	if wr > 0 then
		local q, f = s.powrot, nil
		if type(q) == "function" then q, f = q() end
		if q then -- prosto w tył, a nad kotkiem łukiem
			local dl = (q.Position - cf.Position).Magnitude
			cf, fov = cf:Lerp(q, wr) + Y * (min(5, 0.12 * dl) * sin(pi * wr)), mix(fov, f or 50, wr)
		end
	end
	return cf, fov
end
-- „1 IN N” w tej chwili: na każdym kroku staje na jego liczbie, a potem przewija się do następnej; przed ostatnim krokiem prawie zawisa
function O:_liczba(t, nr)
	local a, b = self.kroki[nr], self.kroki[nr + 1]
	if not b then return a.szansa end
	local q = clamp((t - a.t) / (b.t - a.t), 0, 1)
	local u = if nr == #self.kroki - 1 then 0.14 * wyjscie(q, 2) else clamp((q - 0.22) / 0.78, 0, 1) ^ 1.5
	return floor(a.szansa + (b.szansa - a.szansa) * u + 1e-6)
end

local CZEKA_SCENA, CZEKA_PET = 5, 4 -- najdłuższe czekanie na siatki; potem gra idzie dalej bez nich
function O:ustaw(dt)
	local s = self
	if s.po then return true end
	if not s.gotowe then s:_bramkarz(s.t0) end -- stoi tam, gdzie skończył
	if not s.gotowe then -- pierwsze użycie: siatki jeszcze się budują, scena czeka na pierwszej klatce
		s.czeka += dt
		if s.czeka > CZEKA_SCENA then
			s.napis("wynik", s.wynik)
			s.napis("koniec")
			s:usun()
			return true
		end
		return false
	end
	s.zegar += dt
	local t = s.t + dt
	if s.szybko then -- trzy odcinki, każdy w swoim tempie: do odsłonięcia, puenta (lądowanie, wielkość, wariant), reszta; na granicy staje co do klatki
		s.tS = s.tS or s.t
		local duzo = clamp(#s.wzrost - 1, 0, 3) -- im wyższa wspinaczka, tym więcej czasu na szczeble i mniej na resztę
		local od, do_, czas = s.ODS, s.PUE, 0.55 + 0.13 * duzo
		if s.t < s.ODS then od, do_, czas = s.tS, s.ODS, 0.42 - 0.035 * duzo elseif s.t >= s.PUE then od, do_, czas = s.PUE, s.KON, 0.55 - 0.07 * duzo end
		if s.KONF and s.t >= s.PUE and s.t < s.KY - 0.12 then -- akt sekretnego przewinięty dziesięć razy szybciej byłby samym miganiem: przeskakuje go w całości
			s.t = s.KY - 0.12
			s.tS = s.t
		end
		t = min(do_, s.t + dt * max(1, (do_ - max(od, s.tS)) / czas))
	elseif s.szybkoP and s.t < LAD then
		s.tP = s.tP or s.t
		t = min(LAD, s.t + dt * max(1, (LAD - s.tP) / 0.45)) -- ląduje co do klatki, choćby krok był długi
	end
	if s.t < s.ODS and t >= s.ODS and not s.pet and not s.bezPeta then -- zwierzak jeszcze się buduje: bańka drży dalej
		s.brak += dt
		if s.brak > CZEKA_PET then s.bezPeta = true else t = s.ODS - 0.001 end
	end
	s.t = t
	-- napisy
	local nr = s.nrKroku
	while s.kroki[nr + 1] and t >= s.kroki[nr + 1].t do nr += 1 end
	if nr > s.nrKroku then
		s.nrKroku = nr
		local k = s.kroki[nr]
		s.liczba = k.szansa
		if t < s.ODS then s.napis("tasma", { szansa = k.szansa, nr = nr, ile = #s.kroki, klasa = k.klasa }) end
	elseif nr > 0 and t < s.ODS then
		local n = s:_liczba(t, nr)
		if n ~= s.liczba then
			s.liczba, s.licznik.szansa = n, n
			s.napis("licznik", s.licznik)
		end
	end
	if t >= s.ODS and not s.bylWynik then
		s.bylWynik = true
		s.napis("wynik", s.wynik)
	end
	while s.wzrost[s.nrW + 1] and t >= s.wzrost[s.nrW + 1].u do -- ląduje w kolejnej wielkości
		s.nrW += 1
		s.napis("rozmiar", s.wzrost[s.nrW])
	end
	local function raz(kiedy, co, dane)
		if kiedy and t >= kiedy and not s.napisane[co] then
			s.napisane[co] = true
			s.napis(co, dane)
		end
	end
	if s.PYK then raz(s.PYK, "rozmiar", { id = s.wynik.rozmiar, nr = 0 }) end
	raz(s.W1, "wariant", s.wynik)
	raz(s.LICZ, "szansa", s.wynik)
	if t >= s.KON then
		s.napis("koniec")
		s:usun()
		return true
	end
	s:_rysuj(t)
	return false
end
return O
