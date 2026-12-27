-- Otwieranie notatnika: zeszyt budzi się pod pachą, z obrotem wskakuje w łapki, szarpie się i strzela okładką, a potem idą trzy akty
-- (kostki, światło i godło skilla: NotatnikEfekty.luau; literki, żarówki, tabliczkę szczebla i baner rysuje Interfejs/Ksiega.luau):
--   1 NAPIĘCIE  kartki lecą coraz szybciej w neutralnym świetle; gdy serwer odpowie, bęben zaczyna WSPINACZKĘ od szarej. Każdy szczebel to osobne wydarzenie: szarpnięcie książki,
--               inny ruch kamery i nowa warstwa kostek. Ostatnia kartka waha się w pół drogi, jakby miała opaść, i przeskakuje.
--   2 STRZAŁ    wszystko cichnie i gaśnie, kotek się kuli, książka się zamyka i wybucha kostkami; na mgnienie zawisają w powietrzu i składają się w godło skilla
--   3 FINAŁ     baner strąca godło nad książkę, znaki nazwy wylatują z godła; gdy „1 in N” jest pełne, kotek unosi zeszyt i podskakuje. Sześć klas = sześć różnych finałów.
-- MYTHIC (6): na złotej kartce wszystko cichnie jak przed wybuchem legendy, ale zamiast wybuchu złoto PĘKA: czerwone fale, wyrwane kartki, kotek unosi się nad ziemię. Potem wielkie godło
--               wyrasta przed kotkiem, kamera patrzy z dołu, a świat do końca zostaje nocą.
-- DIVINE (7): idzie drogą MYTHIC, ale czerwień pęka jeszcze raz i zapala się siódmy szczebel.
-- SECRET (8, 0,01%): najpierw cały ZWYKŁY WYNIK (najczęstszy skill z tego notatnika, z banerem i liczbą), i gdy miałyby wskoczyć przyciski, świat zastyga:
--               trzy złote rysy → baner się rozpada i zaczyna się świat tego jednego sekretu (głębia, czarna woda, pustka, sen albo manga) → strony same lecą wstecz → „???” po jego swojemu
--               → cztery znaki po kolei → wybuch i godło w jego oprawie → baner z pełną nazwą i tabliczka SECRET. Do pęknięcia nic nie zdradza sekretu. Chwile są wspólne dla wszystkich pięciu.
--               Zwykły wynik ma własne chwile (n.os, w nim n.os.T), a od rozpadu n.os i n.w są już prawdziwe (n.os.ROZPAD ~= nil).
-- UCZCIWOŚĆ: na oślep nie widać żadnej barwy rzadkości, a wahanie jest tylko przed szczeblem, na który bęben naprawdę wejdzie. Scena nigdy nie udaje, że mogło być lepiej.
-- Wszystko jest funkcją czasu sceny `n.e` (sekundy od pierwszego `ustaw`); miejsca liczą się w układzie kotka, więc może stać gdziekolwiek i patrzeć w dowolną stronę.
--   n = Notatnik.graj({ m = model z Rzeczy.notatnik })        -- kamera rusza z miejsca, w którym jest teraz
--   pozy = n:ustaw(t, dt, cf)   → pola dla Postac:ustaw (czyta, niesie, lapy, glowa, skok, radosc, smutek, kuca, sklon); cf: kotek w świecie, bez skoku
--   n:rysuj(R)                  → po Postac:ustaw; ustawia książkę i światło
--   n:wynik(w)                  → odpowiedź serwera { skill, rzadkosc, szansa, nowy }; od tej chwili n.os ma wszystkie dalsze chwile (w czasie n.e)
--   n:przyspiesz()              → gracz dotknął ekranu: reszta biegnie szybciej, aż stanie liczba. MYTHIC od pęknięcia gra znowu zwykłym tempem, dopóki gracz nie dotknie jeszcze raz.
--   cf, fov = n:kamera(); n:skad() → skąd wylatują znaki (strony, potem godło); n:zamknij(), potem n.koniec = true i n:usun()
--   dla Ksiegi: n.kartka (która ruszyła), n:strona(i) → kiedy zmienia światło, n:barwaKartki(i) → barwa szczebla albo nil, gdy leci na oślep, n:stopien() (szczebel 0–7), n:waha() 0–1,
--               n.cisza 0–1, n:zamarcie(s od wybuchu) → ten sam czas z zatrzymaniem klatki, n.os (chwile), Notatnik.POCZATEK
--   n.os: STAJE, WYBUCH, GODLO, BANER, ZNAK_OD, ZNAK_CO, LOT, SIADA, NAZWA, SZANSA, PELNA, NOWY, GUZIKI; tylko MYTHIC: PEKA, TABLICA; SZCZEBLE[k]: kiedy zapala się szczebel k;
--         SECRET: RYSA, RYSY, ROZPAD, WSTECZ, WSTECZ_K, KARTKI, PYTAJ, ZNIKA, ZNAK_OD, WYBUCH, SIADAJA; n.mrok: od rozpadu do wybuchu
--         każdy sekret ma te same chwile, ale inny obraz (NotatnikEfekty: SCENY, FINALY) i własne ujęcia (MROKI). Dodatkowe dźwięki, tylko tam, gdzie coś widać:
--         otchlan: "cien" (przepływa olbrzymi cień) · "wieloryb" (wyskakuje) · "plusk" (wraca do wody); lotos: "platek" (czerwony płatek dotyka wody) · "pedzel" (i 1–4: zaczyna malować znak);
--         geneza: "serce" (i 1–3: uderza punkt światła) · "lapa" (galaktyki składają się w łapę); sen: "ksiezyc" (wschodzi księżyc-kot);
--         final: "olowek" (i 1–4: zaczyna pisać znak; kończy razem ze "znak") · "wstazka" (spada) · "zakladka" (dotyka stron)
--         dzwieki = { { chwila, co, klasa, i } }: nowe chwile dla Dzwiek.notatnik, po kolei (lista pod N:wynik)
--   kat = Notatnik.kierunek(p, kat, wolne) → najbliższy obrót kotka, przy którym jest miejsce na książkę i kamerę
--   Notatnik.przygotuj(id) → buduje z wyprzedzeniem siatki własnego otwierania; wołane, gdy kotek bierze notatnik pod pachę
-- WŁASNE SCENY W OSOBNYCH MODUŁACH (opis pól na górze obu folderów): NotatnikOtwarcia (każdy notatnik otwiera się inaczej: n.wl) i NotatnikNajlepsze (najlepszy zwykły skill notatnika: n.naj, akt od n.os.AKT do wybuchu)
--   Dłuższe otwieranie zaczyna się przed zerem zegara sceny, więc wszystkie dalsze chwile zostają takie same; n:odPoczatku() → sekundy od pierwszej klatki
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local L = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Efekty = require(script.Parent:WaitForChild("NotatnikEfekty"))
local Otwarcia = require(script.Parent:WaitForChild("NotatnikOtwarcia")) -- [id notatnika] = moduł albo nil
local Najlepsze = require(script.Parent:WaitForChild("NotatnikNajlepsze")) -- [id skilla] = moduł albo nil
local gladko, mix = L.gladko, L.mix
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad, pi, max, min, exp, abs, clamp = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.abs, math.clamp
local N = {}
N.__index = N

---------------------------------------------------------------- oś czasu (sekundy)
local LAPY = { 0.14, 0.54 } -- łapki idą przed siebie
local SKOK = { 0.20, 0.66 } -- zeszyt, który od początku drży pod pachą, przeskakuje z obrotem w łapki
local OTW = { 0.84, 1.00 } -- wcześniej okładka się szarpie, teraz strzela i lekko odbija
local BUCH = OTW[1] + 0.05 -- z otwartych stron sypie się światło i pierwsze literki
N.POCZATEK = { budzi = 0.03, skok = SKOK[1], lapie = SKOK[2], otwiera = OTW[1] } -- chwile dla dźwięku
N.BUCH, N.OTW = BUCH, OTW[1]
-- Bęben na oślep: coraz szybciej, dopóki nie ma odpowiedzi serwera
local KIEDY, TRWA = { 1.10, 1.38, 1.60, 1.78, 1.93 }, { 0.46, 0.42, 0.38, 0.34, 0.32 }
local DALEJ, DTRWA = 0.15, 0.30 -- szósta i każda następna
local SIEGA = 0.24 -- tyle przed pierwszą kartką łapka puszcza okładkę
local SZARA = 4 -- najwcześniej ta kartka może być szarą, czyli pierwszym szczeblem
-- Wspinaczka: CO[k] sekund po poprzednim szczeblu zapala się k-ty; ostatni czeka jeszcze WAHA[k], bo kartka unosi się (UNOSI), drży w pół drogi i dopiero przeskakuje (RWIE)
local CO, LECI = { 0, 0.34, 0.36, 0.44, 0.58 }, { 0.32, 0.32, 0.36, 0.42, 0.50, 0.30, 0.30 }
local WAHA, UNOSI, RWIE = { 0, 0.08, 0.20, 0.30, 0.42 }, 0.20, 0.22
local PEKA, PONAD, PONAD7 = 0.60, 1.45, 0.95 -- MYTHIC: tyle po złotej kartce pęka złoto i tyle po niej zapala się szósty szczebel; DIVINE: siódmy tyle po szóstym
-- Finał, od wybuchu: godlo: kostki złożyły się w godło; baner: uderza; co, lot: znaki nazwy; dalej odstępy: szansa zaczyna rosnąć, stoi, przyciski. cisza: od prawdziwej barwy do wybuchu
local FINAL = {
	{ cisza = 0.26, godlo = 0.17, baner = 0.40, co = 0.08, lot = 0.34, szansa = 0.10, pelna = 0.18, guziki = 0.10 },
	{ cisza = 0.30, godlo = 0.19, baner = 0.46, co = 0.10, lot = 0.36, szansa = 0.12, pelna = 0.24, guziki = 0.14 },
	{ cisza = 0.36, godlo = 0.22, baner = 0.56, co = 0.12, lot = 0.39, szansa = 0.14, pelna = 0.32, guziki = 0.22 },
	{ cisza = 0.42, godlo = 0.26, baner = 0.68, co = 0.14, lot = 0.42, szansa = 0.16, pelna = 0.42, guziki = 0.34 },
	{ cisza = 0.50, godlo = 0.30, baner = 0.90, co = 0.13, lot = 0.42, szansa = 0.16, pelna = 0.50, guziki = 0.40 },
	{ cisza = 0.74, godlo = 0.50, baner = 1.95, co = 0.22, lot = 0.50, szansa = 0.46, pelna = 0.80, guziki = 0.80 },
	{ cisza = 0.80, godlo = 0.50, baner = 2.05, co = 0.22, lot = 0.50, szansa = 0.50, pelna = 0.90, guziki = 0.80 },
}
local ZWYKLY_STOI, DO_ROZPADU, ILE_WSTECZ = 0.55, 1.10, 15 -- SECRET: tyle stoi zwykły wynik, tyle trwają rysy; kartek przewraca się wstecz
N.PISZE = 0.36 -- FINAL CHAPTER i SILENT LOTUS: tyle sekund ołówek albo pędzel pisze jeden znak
local STOP, OD_STOPU = { 0.03, 0.04, 0.06, 0.08, 0.11, 0.18, 0.18, 0.22 }, 0.06 -- na tyle sekund wybuch zastyga w powietrzu
local ZMIANA = 0.45 -- w tej części ruchu kartki zmienia się światło
local PUSC = 0.68 -- w tej części ruchu łapka puszcza kartkę
local SZYBCIEJ, SZYBCIEJ_M = 3, 2 -- tyle razy szybciej po dotknięciu ekranu; MYTHIC po pęknięciu
local function odS(i) return KIEDY[i] or KIEDY[5] + (i - 5) * DALEJ end

---------------------------------------------------------------- miejsca w układzie kotka (−Z przed nim, stopy w zerze)
local NORM, WGORE, KSIAZKA = Efekty.NORM, Efekty.WGORE, Efekty.KSIAZKA
local DLON_X, DLON_V, DLON_GR = 1.72, -0.42, 0.345 -- gdzie pod okładką leży dłoń; połowa jej grubości
local CZYTA = { V3(0.95, 10.15, 0.48), V3(0.04, 4.0, -3.32), 46 } -- kamera nad ramieniem: miejsce, na co patrzy, kąt
local BLISKO = 5.0 -- o tyle stopni zwęża się kąt, gdy rośnie napięcie
local ZBLIZ = 0.26 -- o taką część drogi do książki podjeżdża kamera w ciszy
local BANER = { V3(1.2, 11.4, 7.0), V3(0, 7.2, -3.6), 48 } -- dalej: nad książką jest miejsce na baner i godło, a pod nią widać uszy i łapki kotka
local BANER_M = { V3(1.2, 12.6, 7.0), V3(0, 8.95, -3.6), 48 } -- MYTHIC: kotek wisi w powietrzu, a baner jest niżej
local ZDOLU = { V3(1.3, 6.4, 6.6), V3(0.1, 10.4, -8.0), 62 } -- MYTHIC: zza uszu kotka, w górę, na wielkie godło
local MROKI = { -- SECRET: { miejsce, na co patrzy, kąt } po rozpadzie, w czasie cofania, na „???” i na znaki; każdy sekret ma własne ujęcia
	otchlan = { -- cały czas szeroko, bo z tyłu przepływa olbrzym
		{ V3(1.2, 10.4, 5.6), V3(0, 6.4, -6.0), 53 },
		{ V3(-1.0, 9.4, 6.6), V3(0.4, 7.6, -8.0), 55 },
		{ V3(0.6, 8.9, 7.0), V3(0, 7.9, -8.0), 53 },
		{ V3(0.2, 8.6, 6.8), V3(0, 8.4, -10.0), 53 },
	},
	lotos = { -- prawie nieruchoma, wysoko nad wodą
		{ V3(0.2, 12.4, 6.0), V3(0, 6.0, -9.0), 49 },
		{ V3(0.1, 12.4, 6.0), V3(0, 6.2, -9.0), 48 },
		{ V3(0, 12.2, 6.0), V3(0, 6.6, -9.0), 47 },
		{ V3(0, 11.8, 5.8), V3(0, 7.0, -9.0), 46 },
	},
	geneza = { -- powoli podpływa do punktu
		{ V3(0.8, 10.6, 5.4), V3(0, 6.6, -5.0), 52 },
		{ V3(0.4, 9.4, 6.6), V3(0, 7.7, -6.5), 52 },
		{ V3(0.2, 8.9, 7.2), V3(0, 8.0, -6.5), 50 },
		{ V3(0, 8.7, 6.4), V3(0, 8.1, -6.5), 50 },
	},
	sen = { -- strony wyfruwają w górę i widać, jak układają się w schody; potem wzrok idzie na księżyc
		{ V3(0.9, 10.8, 4.0), V3(0, 5.4, -4.4), 50 },
		{ V3(0.5, 9.6, 5.6), V3(0, 7.4, -6.0), 56 },
		{ V3(0.5, 8.6, 6.8), V3(0, 8.2, -8.0), 52 },
		{ V3(0.2, 8.4, 5.8), V3(0, 8.7, -8.0), 49 },
	},
	final = {
		{ V3(0.7, 10.8, 3.4), V3(0, 5.2, -4.0), 48 },
		{ V3(0.2, 9.9, 1.4), V3(0, 4.9, -3.9), 47 },
		{ V3(0.6, 10.0, 7.2), V3(0, 7.7, -4.0), 50 },
		{ V3(0.3, 9.8, 5.8), V3(0, 7.9, -4.2), 48 },
	},
}
local UNOSZENIE = { sen = { 0.75, 0.10, 1.8 }, otchlan = { 0.40, 0.17, 1.4 }, geneza = { 1.00, 0.12, 1.1 }, lotos = { 0, 0, 0 } } -- po rozpadzie kotek traci ciężar: { jak wysoko, ile się kołysze, jak szybko }
local SPOKOJ = { lotos = 0.15, otchlan = 0.55, geneza = 0.6 } -- jak mocno uderzenia trącają kamerę i książkę (inne: 1); w ciszy lotosu prawie nic nie drży
local WYJSCIE = { V3(0.4, 11.6, 11.5), V3(0, 4.6, -1.4) } -- przy zamykaniu kamera cofa się w stronę zwykłej, za kotkiem
local DLON_SR = 0.304 -- kość dłoni jest w nadgarstku, środek dłoni tyle dalej
local PRZELOT = V3(-3.8, 6.4, -3.0) -- tędy zeszyt leci spod pachy w łapki
-- co robi szczebel (1–6): szarpnięcie książki { w prawo, w górę strony, obrót }, obrót kamery dookoła kotka, o ile kotek unosi się nad ziemię
local SZARPIE = { { 0, 0.06, 0 }, { -0.10, 0.08, 3 }, { 0.16, 0.10, -4.5 }, { -0.20, 0.18, 6.5 }, { 0.12, 0.30, -9 }, { 0, 0.42, 12 }, { 0, 0.50, -14 } }
local OKRAZA = { [0] = 0, 0, 6, -6, 10, -10, 0, 0 }
local UNOSI_KOTKA = { [0] = 0, 0, 0, 0, 0.07, 0.24, 0.62, 0.80 }
local SKOKI = { 1, 1, 2, 2, 3, 0, 0, 0 } -- podskoki przy pełnej liczbie; przy MYTHIC kotek wisi w powietrzu
local function zTablicy(T, x) -- wartość między szczeblami
	local i = math.floor(x)
	return if i >= 7 then T[7] else mix(T[i], T[i + 1], x - i)
end

function N.graj(o)
	local s = setmetatable({ m = o.m, ef = Efekty.nowe(), e = 0, tempo = 1, kartka = 0, cisza = 0, nap = 0, szcz = 0, okr = 0, koniec = false }, N)
	local W = Otwarcia[o.m.id]
	if W then -- własne otwieranie kończy się w tej samej chwili zegara co zwykłe (OTW[2]), więc dłuższe rusza przed zerem
		s.wl, s.e = W, OTW[2] - W.czas
		s.OTW = s.e + W.otwiera
		s.BUCH = s.OTW + 0.05
		s.ef:wezOtwarcie(W)
	end
	return s
end
function N.przygotuj(id)
	if Otwarcia[id] then Efekty.przygotuj(Otwarcia[id].wzory) end
end
function N:odPoczatku() return if self.wl then self.e - OTW[2] + self.wl.czas else self.e end

---------------------------------------------------------------- kartki
function N:_od(i) -- kiedy rusza i-ta kartka
	local K = self.K
	return if not K or i <= K then odS(i) else self.odK[min(i - K + 1, #self.odK)]
end
function N:_dl(i) -- jak długo leci
	local K = self.K
	return if K and i > K then self.dlK[min(i - K + 1, #self.dlK)] else TRWA[i] or DTRWA
end
function N:strona(i) -- kiedy i-ta kartka zmienia światło
	local K = self.K
	return if K and i >= K then self.os.SZCZEBLE[min(i - K + 1, #self.os.SZCZEBLE)] else odS(i) + ZMIANA * (TRWA[i] or DTRWA)
end
function N:nrKartki(i) return if self.K and i >= self.K then i - self.K + 1 else (i - 1) % 5 + 1 end -- szczebel; na oślep tylko numer nuty
function N:szczebel(j) return Katalog.RZADKOSCI[self.szczeble[min(j, #self.szczeble)]] end -- wpis rzadkości j-tego szczebla; w dalszych notatnikach pierwszy to już LEGENDARY albo DIVINE
function N:barwaKartki(i) return if self.K and i >= self.K then self:szczebel(i - self.K + 1).kolor else nil end
function N:swieci() -- która kartka teraz świeci
	local i = self.kartka
	while i > 0 and self.e < self:strona(i) do i -= 1 end
	return i
end
function N:stopien() -- na którym szczeblu jest wspinaczka; 0, dopóki kartki lecą na oślep, i po rozpadzie
	return if self.K and not self.os.ROZPAD then clamp(self:swieci() - self.K + 1, 0, 7) else 0
end
function N:_u(i, q) -- jak daleko (0–1) jest i-ta kartka q sekund po ruszeniu
	if not self.K or i ~= self.wahaNr or q <= 0 then return clamp(q / self:_dl(i), 0, 1) end
	if q < UNOSI then return 0.38 * (1 - (1 - q / UNOSI) ^ 2) end
	q -= UNOSI
	if q < self.wahaS then return mix(0.38, 0.20, gladko(0, 0.85, q / self.wahaS)) + 0.018 * sin(58 * q) end -- prawie opada
	return mix(0.20, 1, gladko(0, 1, (q - self.wahaS) / RWIE))
end
function N:waha() -- 0–1: kartka zawisła w pół drogi (tabliczka i żarówki drżą razem z nią)
	local i = self.wahaNr
	if not i then return 0 end
	local q = self.e - self:_od(i) - 0.5 * UNOSI
	return if q > 0 and q < 0.5 * UNOSI + self.wahaS then gladko(0, 0.12, q) else 0
end
function N:_kartki(e) -- → jak daleko jest każda z trzech luźnych kartek i która leży wyżej; numer ostatnio ruszonej
	local ost = self.ost or math.huge
	local ile = self.kartka
	while ile < ost and e >= self:_od(ile + 1) do ile += 1 end
	self.kartka = ile
	local u, w = {}, {}
	for j = 1, 3 do
		local i = ile - (ile - j) % 3 -- ostatni ruch tej kartki
		if i < 1 then
			u[j], w[j] = 0, 4 - j
		elseif i == ile - 2 and ile < ost and e >= self:_od(ile) + self:_dl(ile) then -- przykryta po lewej: wraca niezauważona na prawą
			u[j], w[j] = 0, 1
		else
			u[j], w[j] = self:_u(i, e - self:_od(i)), 3 - (ile - i)
		end
	end
	return u, w, ile
end
function N:_wstecz(e) -- SECRET: to samo co _kartki, tylko z lewej na prawą
	local T = self.os.KARTKI
	local ile = self.wst or 0
	while T[ile + 1] and e >= T[ile + 1][1] do ile += 1 end
	self.wst = ile
	local u, w = {}, {}
	for j = 1, 3 do
		local i = ile - (ile - j) % 3
		if i < 1 then
			u[j], w[j] = 1, 4 - j
		elseif i == ile - 2 and ile < #T and e >= T[ile][1] + T[ile][2] then
			u[j], w[j] = 1, 1
		else
			u[j], w[j] = 1 - clamp((e - T[i][1]) / T[i][2], 0, 1), 3 - (ile - i)
		end
	end
	return u, w
end
function N:swiatlo() -- → barwa, jak mocno barwi strony (0–1), puls po ostatniej zmianie (1 → 0)
	if self.os and self.os.ROZPAD then return Efekty.swiatloTajne(self.w.skill), 0.85, 0 end
	local i = self:swieci()
	if i < 1 then return Efekty.BLYSK, 0, 0 end
	local K = self.K or math.huge
	local function barwa(j) return Efekty.odcien(j, self.m.id, if j >= K then j - K + 1 else nil, if j >= K then self:szczebel(j - K + 1) else nil) end
	local q = self.e - self:strona(i)
	local x = gladko(0, 0.09, q)
	return barwa(i - 1):Lerp(barwa(i), x), if i >= K then 0.88 else 0.80, exp(-8 * q) * x * (if i >= K then 1 else 0.35) -- na oślep prawie nie pulsuje
end
function N:zamarcie(t) -- sekundy od wybuchu → te same sekundy z zatrzymaniem klatki (na końcu zawsze o tyle samo mniej)
	local S = STOP[self.os.nr]
	return if t < OD_STOPU then t elseif t < OD_STOPU + S then OD_STOPU + 0.12 * (t - OD_STOPU) else t - 0.88 * S
end

---------------------------------------------------------------- jedna chwila
local function bezier(a, b, c, x) return a:Lerp(b, x):Lerp(b:Lerp(c, x), x) end
function N:ustaw(t, dt, cf)
	local m = self.m
	local os_ = self.os
	if not self.od then -- pierwsza klatka: skąd rusza książka i kamera
		self.od = t
		self.skala0 = m.sk
		self.start = if m.zawias then cf:Inverse() * m.zawias * CF(-m.SZER / 2 * m.sk, 0, 0) else CF(-1.6, 1.4, -0.4) -- środek zamkniętej
		local k = workspace.CurrentCamera -- punkty w świecie, bo kotek może się jeszcze obracać
		self.kam0 = { k.CFrame.Position, k.CFrame.Position + k.CFrame.LookVector * max(4, (k.CFrame.Position - cf * V3(0, 3, 0)).Magnitude), k.FieldOfView }
	end
	if self.t then -- własny zegar: po dotknięciu ekranu biegnie szybciej, aż liczba na banerze jest prawie pełna
		if os_ and os_.PEKA and self.e >= os_.PEKA and not self.pekla then self.pekla, self.chce = true, false end -- kto odruchowo stuka, nie przegapi jedynego takiego pokazu
		if os_ and os_.AKT and self.e >= os_.AKT and not self.wAkcie then self.wAkcie, self.chce = true, false end -- własnej sceny najlepszego skilla też nikt nie przeskoczy odruchem
		local cel = if self.chce and os_ and self.e < os_.PELNA - 0.15 then (if self.pekla or self.wAkcie then SZYBCIEJ_M else SZYBCIEJ) else 1
		self.tempo += (cel - self.tempo) * (1 - exp(-(dt or 1 / 60) * (if cel < self.tempo then 30 else 16)))
		self.e += (t - self.t) * self.tempo
	end
	local T = os_ and os_.T
	if T and self.e >= T.RYSA and not self.stanal then self.stanal, self.chce = true, false end -- tego nikt nie ma przeskoczyć odruchem: dotknięcie działa dopiero po rozpadzie
	if T and self.e >= T.ROZPAD then -- zwykły wynik znika, od teraz obowiązuje prawdziwy
		self.osZ, self.os, self.w, os_ = os_, T, self.tajny, T
		self.pekla, self.chce, self.szcz = true, false, 0
	end
	self.mrok = os_ ~= nil and os_.ROZPAD ~= nil and self.e < os_.WYBUCH
	self.t, self.dt = t, dt
	local e = self.e
	self.cf = cf
	local zam = if self.zo then e - self.zo else -1 -- od zamknięcia
	local nr = self:_moc()

	-- książka: skok po łuku w łapki, lekkie ugięcie, potem oddech
	local W = self.wl
	local qw = self:odPoczatku()
	local wlasne = W ~= nil and qw < W.czas -- trwa własne otwieranie: miejsce książki i pozę kotka podaje moduł
	local x = if W then 1 else gladko(SKOK[1], SKOK[2], e)
	local q = max(0, e - (if W then OTW[2] - W.czas + W.lapie else SKOK[2]))
	self.nap = if e < OTW[2] then 0 else 1 - exp(-(e - OTW[2]) / 0.85) -- napięcie rośnie aż do wybuchu
	local ci, pk = 0, 0
	if os_ then
		ci = gladko(if os_.AKT then os_.WYBUCH - 0.42 else os_.STAJE + 0.08, os_.WYBUCH - 0.08, e) -- ostatnie 0,08 s nic się nie rusza
		if os_.PEKA then
			ci = max(ci, 0.88 * gladko(os_.SZCZEBLE[5] + 0.08, os_.PEKA - 0.08, e) * (1 - gladko(os_.PEKA, os_.PEKA + 0.07, e))) -- jak przed wybuchem legendy
			pk = gladko(os_.PEKA, os_.PEKA + 0.10, e) * (1 - ci)
		end
	end
	self.cisza = ci
	local wyb = if os_ then e - os_.WYBUCH else -1
	if wyb > 0 then pk = 0 end
	local mr = if self.mrok then gladko(os_.ROZPAD, os_.ROZPAD + 0.5, e) else 0 -- 0–1: zapadł mrok
	local ws = if self.mrok then gladko(os_.WSTECZ - 0.2, os_.WSTECZ_K, e) * (1 - gladko(os_.WSTECZ_K, os_.WSTECZ_K + 0.08, e)) else 0 -- strony lecą wstecz, coraz szybciej
	local cel = KSIAZKA + V3(0, 0.035 * sin(t * 2.1) - 0.46 * exp(-9 * q) * sin(16 * q), 0.02 * sin(t * 1.6))
	local ku, kw, ile = self:_kartki(e)
	if os_ and os_.ROZPAD then ku, kw = self:_wstecz(e) end
	local kolysz, trzes = 0, 0
	local rys = 0 -- 1 → 0 po każdej rysie i po rozpadzie
	local RY = os_ and (os_.RYSY or T and T.RYSY)
	if RY then
		for _, od in RY do if e > od and e < od + 1 then rys = max(rys, exp(-8 * (e - od))) trzes += rad(5) * exp(-8 * (e - od)) * sin(34 * (e - od)) end end
	end
	if self.mrok then
		local sp = SPOKOJ[self.w.skill] or 1
		cel += V3(0, 0.40 * gladko(os_.WSTECZ, os_.WSTECZ_K, e), 0) + V3(0.05 * sin(e * 61), 0.05 * sin(e * 47), 0) * (ws * sp)
		trzes += rad(3) * ws * sp * sin(e * 43)
		local od = e - os_.PYTAJ -- każdy znak zapytania odbija się od książki
		if od > 0 and od < 3 * os_.PYT_CO then cel -= NORM * 0.34 * sp * exp(-10 * (od % os_.PYT_CO)) end
	end
	local rwie = if not W and e < OTW[1] then gladko(SKOK[2] + 0.02, OTW[1], e) else 0 -- zamknięta szarpie się w łapkach
	trzes = rad(3.4) * rwie * sin(e * 52)
	-- szczebel wspinaczki: szarpnięcie książki (każdy w inną stronę i mocniej), kopnięcie w stronę kamery
	local st = self:stopien()
	self.szcz += (st - self.szcz) * (1 - exp(-(dt or 1 / 60) * 14))
	local krok, qk = 0, 9
	if st > 0 and wyb < 0 then
		qk = e - self:strona(self:swieci())
		krok = exp(-9 * qk)
		local s, w = SZARPIE[st], exp(-8 * qk) * sin(21 * qk) * (1 - ci)
		cel += V3(s[1] * w, 0, 0) + WGORE * (s[2] * w) + NORM * ((0.08 + 0.05 * st) * krok * (1 - ci))
		trzes += rad(s[3]) * w
	end
	self.krok, self.qk = krok, qk
	local wah = self:waha() * (1 - ci)
	if ile > 0 and wyb < 0 then
		local cykl = (e - self:_od(ile)) / self:_dl(ile)
		if cykl < 1.3 then kolysz = rad(1.6) * sin(pi * clamp(cykl / 1.3, 0, 1)) end
		trzes += rad(1.5 * self.nap ^ 2 + 0.25 * self.szcz + 1.6 * wah + 4.2 * pk) * (1 - ci) * (1 - mr) * sin(e * 41) * (0.6 + 0.4 * sin(e * 27)) -- książka drży coraz mocniej, w ciszy zamiera
	end
	-- kotek: kuli uszy, gdy zeszyt się budzi i w ciszy; złoty szczebel unosi go nad ziemię; wybuch podrzuca go i odchyla; przy pełnej liczbie unosi zeszyt nad głowę i skacze
	local skok, kuca, sklon, radosc = 0, 0, 0, 0
	local zw = if W then 0 else 1 -- zwykłe otwieranie: kotek kuli się i przysiada na początku
	local strach = zw * 0.9 * gladko(0, 0.05, e) * (1 - gladko(0.24, 0.55, e)) + 0.55 * rwie + 0.45 * krok + 0.35 * wah + 0.5 * pk + 0.7 * rys + (if self.mrok then 0.75 * mr * (1 - gladko(os_.PYTAJ - 0.1, os_.PYTAJ + 0.1, e)) else 0)
	kuca = zw * 0.13 * gladko(0, 0.12, e) * (1 - gladko(0.18, 0.36, e)) + (if q > 0 then 0.24 * exp(-7 * q) * min(1, 14 * q) else 0) + 0.07 * wah
	local lot = zTablicy(UNOSI_KOTKA, self.szcz) * (1 + 0.14 * sin(5 * e))
	if os_ then
		if wyb < 0 then
			local UN = UNOSZENIE[self.w.skill]
			strach, kuca, sklon = max(strach, 0.9 * ci), kuca + 0.26 * ci, 6 * ci
			skok = lot * (1 - 0.9 * ci) + (if self.mrok then (if UN then (UN[1] + UN[2] * sin(UN[3] * e)) * gladko(os_.WSTECZ, os_.WSTECZ_K, e) else 0.10 * gladko(os_.ZNAK_OD, os_.WYBUCH, e)) * (1 - ci) else 0)
			kuca += 0.16 * mr * (1 - gladko(os_.PYTAJ or 0, (os_.PYTAJ or 0) + 0.3, e))
		else
			local s0 = 0.36 + 0.02 * nr
			if nr >= 6 then -- unosi się powoli i wisi do końca
				skok = (0.06 + 1.15 * gladko(0.02, 1.1, wyb) + 0.12 * sin(1.7 * wyb) * gladko(0.6, 1.4, wyb)) * (if zam > 0 then 1 - gladko(0, 0.34, zam) else 1)
			elseif wyb < s0 then
				skok = (0.16 + 0.06 * nr) * sin(pi * wyb / s0)
			end
			strach, sklon = exp(-4 * wyb), mix(6, -15 * exp(-(if nr >= 6 then 1.1 else 3.2) * wyb), min(1, 16 * wyb))
			kuca = 0.26 * exp(-18 * wyb) + (if wyb > s0 and nr < 6 then 0.16 * exp(-9 * (wyb - s0)) * min(1, 16 * (wyb - s0)) else 0)
		end
		local w, gas, nrW = e - os_.PELNA, 1, nr
		if w < -0.3 and self.osZ then w, gas, nrW = e - self.osZ.PELNA, 1 - gladko(os_.ROZPAD, os_.ROZPAD + 0.35, e), self.osZ.nr end -- radość ze zwykłego wyniku gaśnie po rozpadzie
		local S1 = 0.38 -- jeden podskok
		if nr < 6 then kuca += (0.06 + 0.03 * nr) * gladko(-0.16, -0.03, w) * (1 - gladko(-0.03, 0.05, w)) end -- przysiad tuż przed
		if w > 0 then
			local i = w // S1
			if i < SKOKI[nrW] then skok += gas * (0.07 + 0.09 * nrW) * sin(pi * (w % S1) / S1) * (1 - 0.28 * i) end
			local dlugo = 0.5 + 0.28 * nrW
			local u = min(1, 1 - exp(-11 * w) * cos(13 * w)) * mix(1, 0.25, gladko(dlugo, dlugo + 0.6, w)) * (if zam > 0 then 1 - gladko(0, 0.2, zam) else 1) * gas
			cel += V3(0, 0.14 + 0.07 * min(nrW, 5), 0.05 * nrW) * u
			radosc = gas * min(1, 0.34 + 0.14 * nrW) * gladko(0, 0.2, w) * mix(1, 0.4, gladko(1.6, 3, w))
		end
	else
		skok = lot
	end
	cel += V3(0, skok, 0) - NORM * 0.22 * ci * (if wyb < 0 then 1 else 0)
	if wyb > 0 then cel += NORM * (0.24 + 0.05 * nr) * exp(-7 * wyb) * sin(16 * wyb) end -- odrzut
	local strona = CFrame.fromMatrix(cel, WGORE:Cross(-NORM), WGORE, -NORM) * KAT(0, kolysz, 0.4 * kolysz + trzes) -- X w lewo od kotka, Y w górę strony, strony patrzą w −Z
	local qo = e - self.OTW
	local otw = if qo > 0.5 then 1 elseif qo > 0 then 1 - exp(-20 * qo) * cos(20 * qo) else 0.11 * rwie * abs(sin(38 * qo))
	if wyb < 0 then otw *= 1 - 0.52 * ci else otw *= 1 - 0.52 * exp(-26 * wyb) * cos(30 * wyb) * (if wyb < 0.4 then 1 else 0) end -- okładki składają się do środka i odskakują
	local sk = mix(self.skala0 or 1, 1, x)
	local srodek = strona
	if x < 1 then
		local bu = gladko(0, 0.06, e) * (1 - gladko(SKOK[1], SKOK[1] + 0.10, e)) -- drży pod pachą, coraz mocniej
		local od = self.start * CF(0.05 * bu * sin(e * 61), 0.06 * bu * sin(e * 47), 0) * KAT(0, 0, rad(7) * bu * sin(e * 55))
		local z = od:Lerp(strona, x) -- bokiem obok głowy, w łapki wpada z góry, po drodze robi pełny obrót
		srodek = (z.Rotation + bezier(od.Position, PRZELOT, cel, x)) * KAT(0, 0, 2 * pi * x)
	end
	local r = if wlasne then W.ustaw(self, qw, { start = self.start, strona = strona, skala0 = self.skala0 or 1, otw = otw }) else nil -- własne otwieranie
	local kt = if self.naj and self.naj.kotek and os_ and e >= os_.AKT and zam < 0 then self.naj.kotek(self, e - os_.AKT, wyb) else nil -- własna scena najlepszego skilla: dodatki do pozy
	if r then srodek, sk, otw = r.srodek or srodek, r.sk or sk, r.otw or otw end
	for _, d in { r or false, kt or false } do
		if d then
			skok, kuca, sklon = skok + (d.skok or 0), kuca + (d.kuca or 0), sklon + (d.sklon or 0)
			radosc, strach = max(radosc, d.radosc or 0), max(strach, d.strach or 0)
		end
	end
	if zam > 0 then
		otw *= 1 - gladko(0, 0.16, zam) -- klap, podskakuje, kręci się i znika
		sk = max(0.04, sk * (1 + 0.10 * sin(pi * clamp((zam - 0.10) / 0.16, 0, 1))) * (1 - gladko(0.24, 0.44, zam)))
		srodek = (srodek + V3(0, 1.0 * sin(0.5 * pi * gladko(0.12, 0.40, zam)), 0)) * KAT(0, 0, 3.6 * gladko(0.14, 0.46, zam))
	end
	self.zawias = cf * srodek * CF(m.SZER / 2 * sk * (1 - otw), 0, 0)
	self.otw, self.sk, self.strony, self.wyzej, self.gdzie = otw, sk, ku, kw, srodek.Position
	m:katy(otw)

	-- dłonie: pod okładkami, palcami w górę strony, lekko do środka
	local baza = strona * CF(m.SZER / 2 * (1 - otw), 0, 0)
	local function dlon(zaw, k, znak, xl, v, bok) -- zaw: grzbiet; k: kąt okładki; znak: 1 tylna (prawa), −1 przednia (lewa)
		local o = zaw * KAT(0, -k, 0)
		local n = o.ZVector * -znak
		local p = o * V3(-xl, v, znak * ((if znak > 0 then m.grubP else m.grub) + DLON_GR))
		local y = -o.YVector
		return CFrame.fromMatrix(p + y * DLON_SR, y:Cross(-n), y, -n) * KAT(0, 0, bok)
	end
	local prawa = dlon(baza, m.kp, 1, DLON_X, DLON_V, rad(9))
	local lewaZ = dlon(baza, m.kp, 1, 0.16, DLON_V, rad(-9)) -- pod zamkniętą książką
	local lewaO = dlon(if os_ and zam <= 0 then baza else strona, if os_ and zam <= 0 then m.kl else m.klO, -1, DLON_X, DLON_V, rad(-9)) -- pod lewą okładką; we własnym otwieraniu notatnika tam, gdzie okładka jest naprawdę
	local ol = min(1, otw)
	local lewa = lewaZ:Lerp(lewaO, if os_ and zam <= 0 then 1 else ol) - NORM * (if os_ and zam <= 0 then 0 else 0.22 * sin(pi * ol)) + V3(0, -1.3, 0) * (zw * sin(pi * gladko(0, 0.6, e) ^ 0.6)) -- najpierw w dół, żeby zeszyt miał którędy wylecieć
	-- prawa łapka przy kartkach: chwyta brzeg od góry, przetacza się pod niego, puszcza za połową i wraca po następną
	local wzrok = 0.5
	local function przy(px, h, kat) -- miejsce dłoni nad stronami: px w prawo od grzbietu, h nad stroną; palce w stronę grzbietu, więc ręka sięga z boku
		local y = V3(-0.80, -0.60, 0)
		return strona * CF(-px, DLON_V - 0.25, -h) * KAT(0, kat, 0) * CFrame.fromMatrix(y * DLON_SR, V3(0, 0, 1), y)
	end
	local ostk = self.ost
	local function okres(i) -- jeden ruch łapki tam i z powrotem; kartkę, która się waha, trzyma aż do przeskoku
		if ostk and i == self.wahaNr then return (UNOSI + self.wahaS + 0.5 * RWIE) / PUSC end
		return if i == ostk then self:_dl(i) * 0.72 else min(self:_od(i + 1) - self:_od(i), 0.6)
	end
	local function chwyt(i, c) -- c 0–1: część cyklu tej kartki; za PUSC łapka zostaje, a kartka leci dalej sama
		if c > PUSC - 0.15 then c = PUSC - 0.15 * exp((PUSC - 0.15 - c) / 0.15) end
		local b, k = m:brzeg(self:_u(i, c * okres(i)))
		local a = mix(rad(90), rad(-55), gladko(0, 0.42, c))
		local kx, kh = cos(k), sin(k)
		return V3(-b.X, -b.Z, 0) + (V3(kx, kh, 0) * cos(a) + V3(-kh, kx, 0) * sin(a)) * 0.38, k
	end
	local CHW = chwyt(1, 0)
	local POD = V3(DLON_X, -(m.grubP + DLON_GR), 0)
	local lokiec = 0
	if e > KIEDY[1] - SIEGA and zam <= 0 then
		local p, kat = CHW, 0
		local c = 0
		if ile == 0 then
			p = bezier(POD, V3(3.05, -0.05, 0), CHW, gladko(KIEDY[1] - SIEGA, KIEDY[1], e))
		else
			local ostatnia, ok = ile == ostk, okres(ile)
			c = (e - self:_od(ile)) / ok
			if ostatnia and c > PUSC then c = PUSC + (c - PUSC) * ok / 0.36 end -- po puszczeniu wraca pod okładkę zawsze tak samo szybko
			local z, k = chwyt(ile, min(c, 3))
			local w = (1 - gladko(0.55, 1, c)) * clamp(ok / 0.26, 0.45, 1) -- przy szybkich kartkach łapka tylko śmiga przy brzegu
			local wraca = CHW + V3(0, 0.45 * sin(pi * clamp((c - 0.5) / 0.5, 0, 1)) ^ 2, 0)
			if ostatnia then wraca = bezier(CHW + V3(0, 0.6, 0), V3(3.2, 0.1, 0), POD, gladko(PUSC, 2.7, c)) end
			p = wraca:Lerp(z, w)
			kat = 0.3 * k * w
		end
		wzrok = p.X
		-- na początku i na końcu łapka jest dokładnie tam, gdzie podpiera okładkę
		lokiec = if ile == 0 then gladko(KIEDY[1] - SIEGA, KIEDY[1] - 0.03, e) elseif ile == ostk then 1 - gladko(1.6, 2.7, c) else 1
		prawa = prawa:Lerp(przy(p.X, p.Y, kat), lokiec)
	end

	-- głowa: patrzy za łapką, a gdy z książki wyskakuje godło (albo „???”), podnosi wzrok
	if self.mrok then wzrok = 0.4 end
	if r then prawa, lewa = r.prawa or prawa, r.lewa or lewa end
	local czy = (if r then r.lapy or 1 else gladko(LAPY[1], LAPY[2], e)) * (if zam > 0 then 1 - gladko(0.12, 0.44, zam) else 1)
	local wgore = if os_ then gladko(os_.WYBUCH - 0.02, os_.WYBUCH + 0.4, e) else 0
	if os_ and os_.ROZPAD then wgore = max(wgore, gladko(os_.PYTAJ - 0.05, os_.PYTAJ + 0.3, e), 1 - gladko(os_.ROZPAD, os_.ROZPAD + 0.4, e)) end
	self.hx = (self.hx or 0.5) + (wzrok - (self.hx or 0.5)) * (1 - exp(-(dt or 1 / 60) * 9))
	local glowa = { mix(-15 - 7 * ci, 5 + 4 * radosc + (if nr >= 6 then 8 else 0), wgore) + 1.2 * sin(t * 1.9) + 5 * krok, -(self.hx - 0.4) * 8 * (1 - wgore) + 1.5 * sin(t * 0.9) * wgore }
	for _, d in { r or false, kt or false } do
		if d and d.glowa then glowa[1], glowa[2] = glowa[1] + d.glowa[1], glowa[2] + d.glowa[2] end
	end
	self.koniec = zam > 0.50
	strach *= 1 - radosc
	local poza = { radosc = radosc, smutek = strach, kuca = kuca, sklon = sklon - 10 * strach, czyta = czy, niesie = if r then r.niesie or 0 else 1 - gladko(0.17, 0.42, e), lapy = { Right = cf * prawa, Left = cf * lewa, lokiec = lokiec }, glowa = glowa, skok = skok, trzyma = 0 }
	for _, d in { r or false, kt or false } do
		if d and d.pozy then for k, v in d.pozy do poza[k] = v end end -- inne pola Postac:ustaw: kop, zamach, broni, zaGlowe…
	end
	return poza
end
function N:_moc() return if not self.w then 0 elseif self.w.rzadkosc == "secret" then 8 else self.klasa end -- klasa wyniku 1–8 (Wzory.klasaSkilla): od niej zależy rozmach

---------------------------------------------------------------- odpowiedź serwera: od której kartki zaczyna się wspinaczka i co kiedy się dzieje
-- Nowe chwile dla dźwięku (os.dzwieki, gra je Ksiega):
--   "waha" (szczebel, z którego kartka próbuje się wyrwać; od rzadkich) · "cisza" (klasa; świat gaśnie przed wybuchem; przy MYTHIC dwa razy: 5 na złotej kartce, potem 6) · "peka" (6; złoto pęka) ·
--   SECRET (klasa zawsze 8): "rysa" (i 1–3) · "rozpad" (baner pęka na kawałki, zapada mrok) · "wstecz" (i: która kartka leci wstecz, 1–15) · "pytajnik" (i 1–3) · "zbiera" („???” wpadają na siebie) ·
--   "znak" (i 1–4: znak nazwy staje na środku ekranu); przed nim "cisza" po ostatniej kartce i drugi raz przed wybuchem ·
--   "godlo" (klasa; kostki zderzyły się w godło) · "korona" (6; tabliczka MYTHIC siada na banerze) · "ziemia" (klasa, i: która fala kostek po ziemi; od zielonych)
local function zwyklyWynik(id) -- co najczęściej wypada z tego notatnika: to widać, zanim sekret pęknie
	local naj, waga = "dzwiek", 0
	local n = Katalog.wg.NOTATNIKI[id]
	for _, k in Katalog.SKILLE do
		local x = n and n.szanse[k.id] or 0
		if x > waga and Wzory.klasaSkilla(id, k.id) <= 5 then naj, waga = k.id, x end
	end
	return { skill = naj, rzadkosc = Katalog.wg.SKILLE[naj].rzadkosc, szansa = Wzory.szansaSkilla(naj), nowy = false }
end
local function chwileTajne(o, skill) -- o: chwile zwykłego wyniku → chwile prawdziwego
	local R = o.PELNA + ZWYKLY_STOI
	local Z = R + DO_ROZPADU
	local T = { nr = 8, SZCZEBLE = o.SZCZEBLE, RYSA = R, RYSY = { R, R + 0.44, R + 0.80, Z }, ROZPAD = Z, WSTECZ = Z + 0.75, WSTECZ_K = Z + 2.80, KARTKI = {}, PYT_CO = 0.26, ZNAK_CO = 0.44, LOT = 0.26 }
	local d = { { Z, "rozpad", 8 } }
	for i = 1, ILE_WSTECZ do -- pierwsza powoli, jakby ktoś ją odwracał, ostatnie jak wicher
		local u = (i - 1) / (ILE_WSTECZ - 1)
		local dl = mix(0.50, 0.24, u)
		T.KARTKI[i] = { T.WSTECZ + (T.WSTECZ_K - T.WSTECZ - 0.24) * u ^ 0.6, dl }
		table.insert(d, { T.KARTKI[i][1] + 0.2 * dl, "wstecz", 8, i })
	end
	table.sort(d, function(a, b) return a[1] < b[1] end)
	T.PYTAJ = T.WSTECZ_K + 0.40
	T.ZNIKA = T.PYTAJ + 2 * T.PYT_CO + 1.05
	T.ZNAK_OD = T.ZNIKA + 0.40
	T.STAJE = T.ZNAK_OD + 3 * T.ZNAK_CO + T.LOT + 0.10 -- ostatnia cisza: wszystkie cztery znaki wiszą
	T.WYBUCH = T.STAJE + 0.62
	T.GODLO, T.BANER = T.WYBUCH + 0.50, T.WYBUCH + 2.30
	T.SIADAJA = {}
	for i = 1, 4 do T.SIADAJA[i] = T.BANER + 0.02 + 0.11 * i end
	T.SIADA = T.SIADAJA[4]
	T.NAZWA, T.TABLICA = T.SIADA + 0.10, T.SIADA + 0.55
	T.SZANSA = T.TABLICA + 0.40
	T.PELNA = T.SZANSA + 1.00
	T.NOWY, T.GUZIKI = T.PELNA + 0.10, T.PELNA + 0.75
	table.insert(d, { T.WSTECZ_K + 0.02, "cisza", 8 })
	for i = 1, 3 do table.insert(d, { T.PYTAJ + (i - 1) * T.PYT_CO, "pytajnik", 8, i }) end
	table.insert(d, { T.ZNIKA, "zbiera", 8 })
	for i = 1, 4 do table.insert(d, { T.ZNAK_OD + (i - 1) * T.ZNAK_CO + T.LOT, "znak", 8, i }) end
	for _, x in { { T.STAJE + 0.08, "cisza", 8 }, { T.GODLO, "godlo", 8 }, { T.TABLICA, "korona", 8 } } do table.insert(d, x) end
	for i, x in Efekty.fale(8) do table.insert(d, { T.PELNA + x, "ziemia", 8, i }) end
	-- chwile tylko jednego sekretu; dźwięk, który ich nie zna, po prostu milczy
	if skill == "sen" then
		table.insert(d, { T.WSTECZ_K + 0.05, "ksiezyc", 8 })
	elseif skill == "final" then
		for i = 1, 4 do table.insert(d, { T.ZNAK_OD + (i - 1) * T.ZNAK_CO + T.LOT - N.PISZE, "olowek", 8, i }) end
		table.insert(d, { T.GODLO + 0.35, "wstazka", 8 })
		table.insert(d, { T.BANER + 0.25, "zakladka", 8 })
	elseif skill == "otchlan" then
		table.insert(d, { T.WSTECZ + 0.15, "cien", 8 })
		table.insert(d, { T.WYBUCH + 0.12, "wieloryb", 8 })
		table.insert(d, { T.WYBUCH + 1.05, "plusk", 8 })
	elseif skill == "lotos" then
		table.insert(d, { T.WSTECZ_K, "platek", 8 })
		for i = 1, 4 do table.insert(d, { T.ZNAK_OD + (i - 1) * T.ZNAK_CO + T.LOT - N.PISZE, "pedzel", 8, i }) end
	elseif skill == "geneza" then
		for i, x in Efekty.SERCE do table.insert(d, { T.ROZPAD + x, "serce", 8, i }) end
		table.insert(d, { T.WYBUCH + 0.55, "lapa", 8 })
	end
	table.sort(d, function(a, b) return a[1] < b[1] end)
	T.dzwieki = d
	-- zwykły wynik nigdy nie dostaje przycisków, a przed rozpadem gra jeszcze trzy rysy
	o.NOWY, o.GUZIKI, o.T = math.huge, math.huge, T
	for i = 1, 3 do table.insert(o.dzwieki, { T.RYSY[i], "rysa", 8, i }) end
	table.sort(o.dzwieki, function(a, b) return a[1] < b[1] end)
end
function N:wynik(w)
	if self.w then return end
	local tajny = w.rzadkosc == "secret"
	if tajny then self.tajny, w = w, zwyklyWynik(self.m.id) end
	local nr = Wzory.klasaSkilla(self.m.id, w.skill)
	self.klasa, self.szczeble = nr, Wzory.szczebleSkilla(self.m.id, w.skill)
	local naj = if not tajny and w.skill == Wzory.najlepszySkill(self.m.id) then Najlepsze[w.skill] else nil
	self.naj = naj
	local K = SZARA
	while odS(K) < self.e do K += 1 end
	self.w, self.K, self.ost = w, K, K + nr - 1
	local s, od, dl = { odS(K) + ZMIANA * (TRWA[K] or DTRWA) }, { odS(K) }, { TRWA[K] or DTRWA }
	local prog = min(nr, 5) -- na tej kartce bęben się waha; przed MYTHIC jest to złota, więc do pęknięcia wszystko biegnie jak u legendy
	for k = 2, nr do
		if k >= 6 then
			s[k] = s[k - 1] + (if k == 6 then PONAD else PONAD7)
			od[k], dl[k] = s[k] - ZMIANA * LECI[k], LECI[k]
		elseif k == prog then
			s[k] = s[k - 1] + CO[k] + WAHA[k]
			od[k], dl[k] = s[k] - (UNOSI + WAHA[k] + 0.09), UNOSI + WAHA[k] + RWIE
			self.wahaNr, self.wahaS = K + k - 1, WAHA[k]
		else
			s[k] = s[k - 1] + CO[k]
			od[k], dl[k] = s[k] - ZMIANA * LECI[k], LECI[k]
		end
	end
	self.odK, self.dlK = od, dl
	local F = FINAL[nr]
	local o = { nr = nr, SZCZEBLE = s }
	o.STAJE = s[nr] -- prawdziwa barwa
	if naj then -- zamiast krótkiej ciszy własny akt
		o.AKT = o.STAJE + naj.od
		o.WYBUCH = o.AKT + naj.akt
		self.ef:wezNajlepsze(naj)
	else o.WYBUCH = o.STAJE + F.cisza end
	o.GODLO = o.WYBUCH + (if naj and naj.godlo then naj.godlo else F.godlo)
	o.BANER = o.WYBUCH + (if naj and naj.baner then naj.baner else F.baner) -- baner spada i uderza
	o.ZNAK_OD, o.ZNAK_CO, o.LOT = o.BANER - 0.06, F.co, F.lot -- cztery znaki nazwy wylatują z godła
	o.SIADA = o.ZNAK_OD + 3 * o.ZNAK_CO + o.LOT
	o.NAZWA, o.SZANSA = o.SIADA + 0.05, o.SIADA + F.szansa
	o.PELNA = o.SZANSA + F.pelna -- liczba stoi
	o.NOWY, o.GUZIKI = o.PELNA + 0.08, o.PELNA + F.guziki -- rzadki finał ma chwilę dla siebie
	if nr >= 6 then o.PEKA, o.TABLICA = s[5] + PEKA, o.SIADA + 0.28 end
	local d = { { if naj then o.WYBUCH - 0.40 else o.STAJE + 0.08, "cisza", nr }, { o.GODLO, "godlo", nr } }
	if nr >= 3 then table.insert(d, 1, { od[prog] + 0.5 * UNOSI, "waha", prog - 1 }) end
	if nr >= 6 then
		table.insert(d, 2, { s[5] + 0.08, "cisza", 5 }) -- złoto cichnie dokładnie jak u legendy
		table.insert(d, 3, { o.PEKA, "peka", 6 })
		if nr == 7 then table.insert(d, 4, { s[6] + 0.10, "peka", 7 }) end
		table.insert(d, { o.TABLICA, "korona", nr })
	end
	for i, x in Efekty.fale(nr) do table.insert(d, { o.PELNA + x, "ziemia", nr, i }) end
	if naj then
		for _, c in naj.chwile or {} do table.insert(d, { o[c[1]] + c[2], c[3], nr, c[4] }) end
		table.sort(d, function(a, b) return a[1] < b[1] end)
	end
	o.dzwieki = d
	self.os = o
	self.ef:wezGodlo(w.skill)
	if tajny then
		chwileTajne(o, self.tajny.skill)
		self.ef:wezTajne(self.tajny.skill)
	end
	return o
end
function N:przyspiesz() self.chce = true end
function N:zamknij() if not self.zo then self.zo = self.e end end
function N:skad() return self.ef.godW or (if self.zawias then self.cf * (KSIAZKA + NORM * 0.15) else self.m.srodek) end

function N:rysuj(R) -- R: kości kotka z tej klatki; scena strzału może się trzymać głowy (motylek na nosie, zez)
	self.R = R or self.R
	local m = self.m
	m:skaluj(self.sk)
	m:poloz(self.zawias, self.otw, self.strony, self.wyzej)
	self.ef:rysuj(self)
end

---------------------------------------------------------------- kamera: okrąża kotka i staje nad jego ramieniem, potem robi miejsce na baner
function N:kamera()
	local e, cf = self.e, self.cf
	local a = self.kam0
	local a1, a2 = cf:PointToObjectSpace(a[1]), cf:PointToObjectSpace(a[2])
	local ek = if self.wl and e < OTW[2] then OTW[2] * self:odPoczatku() / self.wl.czas else e -- przy własnym otwieraniu ta sama droga trwa tyle, ile ono
	local x, xr = gladko(0.04, 1.02, ek), 1 - (1 - gladko(0, 0.94, ek)) ^ 3 -- najpierw się zbliża, potem okrąża
	local o = self.os
	local nr = if o then o.nr else 0
	local b = if o then 1 - (1 - clamp((e - (if nr >= 6 then o.BANER - 0.25 else o.WYBUCH)) / 0.95, 0, 1)) ^ 3.2 else 0 -- wybuch odrzuca kamerę: od razu szybko, potem hamuje
	local wolno = 1 - gladko(1.2, 2.4, self.tempo) -- przyspieszona scena nie kiwa kamerą, bo szachownica pod kotkiem migałaby
	local ci = self.cisza * wolno
	local cp, cl, cf0 = CZYTA[1]:Lerp(KSIAZKA, ZBLIZ * ci), CZYTA[2]:Lerp(KSIAZKA, 0.7 * ci), 0
	-- każdy szczebel podciąga kamerę bliżej, obraca ją w drugą stronę i na chwilę przechyla
	local dt, st, kr = self.dt or 1 / 60, self:stopien(), (self.krok or 0) * (1 - ci) * (1 - b) * wolno
	self.okr += (OKRAZA[st] * (1 - ci) * wolno - self.okr) * (1 - exp(-dt * 8))
	cf0 = CZYTA[3] - BLISKO * self.nap - 0.9 * self.szcz - (0.8 + 0.5 * st) * kr - 2.5 * ci
	local T = if o then o.T or (if o.ROZPAD then o else nil) else nil
	if o and o.ROZPAD then -- SECRET: od banera zwykłego wyniku w dół, do zgasłej książki, i z powrotem w górę
		cp, cl, cf0 = BANER[1], BANER[2], BANER[3]
		for i, w in { { T.ROZPAD, T.ROZPAD + 1.1 }, { T.WSTECZ, T.WSTECZ_K }, { T.WSTECZ_K + 0.05, T.PYTAJ + 0.45 }, { T.ZNAK_OD, T.WYBUCH } } do
			local x, M = gladko(w[1], w[2], e), (MROKI[self.w.skill] or MROKI.sen)[i]
			cp, cl, cf0 = cp:Lerp(M[1], x), cl:Lerp(M[2], x), mix(cf0, M[3], x)
		end
	end
	if nr >= 6 then
		local z = 1 - (1 - clamp((e - o.WYBUCH) / 0.75, 0, 1)) ^ 3
		cp, cl, cf0 = cp:Lerp(ZDOLU[1], z), cl:Lerp(ZDOLU[2], z), mix(cf0, ZDOLU[3] - 3 * gladko(o.GODLO, o.BANER, e), z)
	end
	local BA = if nr >= 6 then BANER_M else BANER
	cp, cl = cp:Lerp(BA[1], b), cl:Lerp(BA[2], b)
	local fov = mix(cf0, BA[3], b)
	if self.zo then
		local w = 0.65 * gladko(0.04, 0.50, e - self.zo)
		cp, cl = cp:Lerp(WYJSCIE[1], w), cl:Lerp(WYJSCIE[2], w)
	end
	-- droga po łuku: kąt, promień i wysokość osobno, więc kamera nigdy nie przelatuje przez kotka
	local ka, kb = math.atan2(a1.X, a1.Z), math.atan2(cp.X, cp.Z)
	local dk0 = self.dk or 0
	local dk = dk0 + (kb - ka - dk0 + pi) % (2 * pi) - pi -- raz wybrana strona zostaje, choć kotek się obraca
	self.dk = dk
	local ra, rb = (a1 * V3(1, 0, 1)).Magnitude, (cp * V3(1, 0, 1)).Magnitude
	local k, r = ka + dk * x + rad(self.okr) * (if o and o.ROZPAD then 0 else 1 - b), mix(ra, rb, xr)
	local p = V3(sin(k) * r, mix(a1.Y, cp.Y, xr), cos(k) * r)
	local q = a2:Lerp(cl, x)
	-- powolny oddech, a przy wybuchu i pełnej liczbie krótkie pchnięcie; drży lekko i tylko od epickich
	p += V3(0.07 * sin(e * 0.9), 0.05 * sin(e * 1.3), 0) * x * (1 - ci * (1 - b))
	local lup = e - self.BUCH -- okładka strzela
	if lup > 0 and lup < 1 then fov += 2.2 * exp(-7 * lup) * cos(11 * lup) * min(1, lup * 30) end
	local przechyl = rad(0.5 + 0.5 * st) * exp(-6 * (self.qk or 9)) * sin(13 * (self.qk or 9)) * (if st % 2 == 0 then 1 else -1) * (1 - ci) * (1 - b) * wolno
	if T and e > T.RYSA and e < T.WYBUCH then
		local sp = if o.ROZPAD then SPOKOJ[self.w.skill] or 1 else 1
		-- rysy, rozpad, „???” i znaki: każde trąca kamerę
		local function traca(od, sila)
			local w = e - od
			if w <= 0 or w > 1 then return end
			fov -= sila * exp(-7 * w) * cos(10 * w) * min(1, w * 30)
			q += V3(sin(w * 47), cos(w * 41), 0) * 0.035 * sila * exp(-9 * w)
		end
		for i, od in T.RYSY do traca(od, 1.0 + 0.7 * i) end
		for i = 0, 2 do traca(T.PYTAJ + i * T.PYT_CO, sp * (1.6 + 0.4 * i)) end
		for i = 0, 3 do traca(T.ZNAK_OD + i * T.ZNAK_CO + T.LOT, sp * (1.5 + 0.5 * i)) end
		przechyl += rad(4) * sp * gladko(T.WSTECZ, T.WSTECZ_K, e) * (1 - gladko(T.WSTECZ_K, T.PYTAJ + 0.2, e)) -- obraz powoli się przekręca, gdy czas się cofa
		fov -= 3 * ci
	end
	if o then
		if o.PEKA and e > o.PEKA and e < o.WYBUCH then -- pęka: obraz trzęsie się coraz mocniej
			local w = gladko(o.PEKA, o.STAJE, e) * (1 - ci)
			q += V3(sin(37 * e), cos(31 * e), 0) * 0.05 * w
			przechyl += rad(1.0) * w * sin(19 * e)
			fov -= 3 * w
		end
		if b > 0 then fov -= 2.6 * gladko(o.SZANSA, o.PELNA, e) * (1 - gladko(0, 0.3, e - o.PELNA)) end -- liczba rośnie, kamera powoli najeżdża
		for _, od in { o.WYBUCH, o.PELNA, o.TABLICA or -9 } do
			local w = e - od
			if w <= 0 or w > 1.5 then continue end
			local cicho = if o.ROZPAD and self.w.skill == "lotos" and od == o.WYBUCH then 0.2 else 1 -- lotos rozkwita bez huku
			fov -= cicho * (0.5 + 0.55 * min(nr, 7)) * mix(0.4, 1, wolno) * exp(-5 * w) * cos(9 * w) * min(1, w * 30)
			if nr >= 4 then q += V3(sin(w * 47), cos(w * 41), 0) * 0.05 * cicho * (min(nr, 7) - 3) * exp(-9 * w) end
		end
	end
	local kat = mix(a[3], fov, x)
	local wk -- ujęcie z modułu: { miejsce, na co patrzy, kąt, waga 0–1, przechył w radianach | nil }
	if self.wl and e < OTW[2] then wk = self.wl.kamera and self.wl.kamera(self, self:odPoczatku())
	elseif self.naj and self.naj.kamera and o and e >= o.AKT and not self.zo then wk = self.naj.kamera(self, e - o.AKT, e - o.WYBUCH) end
	if wk and wk[4] > 0 then p, q, kat, przechyl = p:Lerp(wk[1], wk[4]), q:Lerp(wk[2], wk[4]), mix(kat, wk[3], wk[4]), przechyl + (wk[5] or 0) * wk[4] end
	self.kamP = cf * p
	return cf * CFrame.lookAt(p, q) * KAT(0, 0, przechyl), kat
end

-- wolne(p) → true, gdy w tym miejscu (układ lobby, jak p) nic nie stoi. Książka potrzebuje miejsca przed kotkiem, kamera za nim: najlepiej na sześć studów, a gdy ciasno, tuż za plecami.
function N.kierunek(p, kat, wolne)
	for _, tyl in { 6.0, 2.6 } do
		for i = 0, 11 do
			local k = kat + rad(30) * ((i + 1) // 2) * (if i % 2 == 0 then 1 else -1)
			local przod, bok = V3(-sin(k), 0, -cos(k)), V3(cos(k), 0, -sin(k))
			if wolne(p + przod * 2.4) and wolne(p + przod * 4.4) and wolne(p + przod * 3.4 + bok * 1.6) and wolne(p + przod * 3.4 - bok * 1.6) and wolne(p - przod * 2.6) and wolne(p - przod * tyl) then return k end
		end
	end
	return kat
end

function N:usun()
	self.ef:usun()
	self.m:usun()
end
return N
