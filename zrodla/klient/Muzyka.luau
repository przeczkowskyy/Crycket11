-- Muzyka w tle: „plac” na placu, „boisko” na pasach. Policzona w kodzie (swiat/muzyka_gry), brzmienia wyłącznie CC0 albo własne.
-- PĘTLA BEZ DZIURY: samo przewinięcie TimePosition to 0,07–0,12 s ciszy (zmierzone 25.12.2026), więc każdy utwór mają dwa odtwarzacze na zmianę. W pliku za końcem pętli
-- leży jeszcze raz 1,5 s jej początku: w tym czasie drugi rusza w chwili podanej w zegarze miksera i w 0,35 s przejmuje tę samą muzykę, więc nic się nie przewija i nie ma szwu.
-- W strzale, przy otwieraniu i w notatniku muzyka schodzi prawie do zera, ale gra dalej, dlatego wraca w rytmie.
-- Wczytuje się dopiero to, co potrzebne, naraz najwyżej dwa utwory, a u gracza z wyłączoną muzyką nic. Pusty numer albo nieudane wczytanie to cisza, bez błędów.
--   M.klatka(gdzie, cicho)     co klatkę; gdzie: "plac" albo id krainy (bez własnego utworu gra „boisko”), nil: ekran zasłaniają pasy, więc utwór się nie zmienia; cicho: trwa coś, co ma być słychać samo
--   M.wlacz(tak)               wybór gracza ze stanu; dopóki nikt tego nie zawoła, nic się nie wczytuje
--   M.przelacz(zapisz) → tak   nuta na ekranie i klawisz M; zapisz(tak) → true, gdy serwer przyjął
--   M.takt(kiedy) → ile, dl    dla klaskania trybun (Dzwiek.luau): ile sekund przed chwilą `kiedy` zegara miksera zaczęła się czwórka taktów i ile trwa; nil: gracz nie słyszy muzyki boiska
local SoundService = game:GetService("SoundService")
local M = {}
local GLOSNOSC = 0.30 -- JEDNA LICZBA OD GŁOŚNOŚCI MUZYKI: 0,30 to ok. −28 LUFS, czyli 13 dB ciszej niż pojedynek. 0,42 to o 3 dB głośniej, 0,21 o 3 dB ciszej
-- Pliki: assets/audio/muzyka/crycket11_<nazwa>.ogg. Gra stoi na grupie, więc numer "rbxassetid://…" wpisz w GRUPA. NAGRANIA (kopia na koncie człowieka) liczy się tylko w pliku gry otwartym poza grupą, tak samo jak w Dzwiek.luau.
local NAGRANIA = { plac = "", boisko = "" }
local GRUPA = { plac = "rbxassetid://93418075452033", boisko = "rbxassetid://103672306169112" }
local NUMERY = if game.CreatorType and game.CreatorType == Enum.CreatorType.Group then GRUPA else NAGRANIA
local UTWORY = { -- petla: długość w sekundach co do próbki (wypisuje ją swiat/muzyka_gry/komponuj.py), bez zakładki; takty po cztery ćwierćnuty
	plac = { petla = 5120000 / 48000, taktow = 48 },
	boisko = { petla = 4887200 / 48000, taktow = 56 },
}
M.NUMERY, M.UTWORY = NUMERY, UTWORY -- do testu (narzedzia/podglad/muzyka_test.luau)

local ZAPAS = 1.5 -- tyle przed końcem pętli planujemy następny przebieg
local ROZRUCH = 0.45 -- odtwarzacz, któremu damy za mało czasu, rusza spóźniony (Dzwiek.luau: zwykle wystarcza 0,16, na wolnym telefonie 0,45)
local SZEW = 0.35 -- w tyle sekund drugi odtwarzacz przejmuje pętlę; zakładka w pliku ma 1,5
local PRZEJSCIE = 1 -- plac ↔ boisko
local CICHO, W_DOL, W_GORE = 0.05, 0.3, 1.2 -- strzał i otwieranie: część zwykłej głośności, sekundy w dół i z powrotem
local WYLACZ, WLACZ = 0.25, 0.5 -- nuta na ekranie
local CZEKAJ = 6 -- gdy nowy utwór się wczytuje, stary gra jeszcze najwyżej tyle
local PRZEBIEGA = 0.5 -- kto był w krainie krócej, nie wczytuje jej utworu
local SPRZATAJ = 20 -- tyle po wyłączeniu muzyki nagrania zostają w pamięci (kto stuka w nutę dwa razy, nie czeka drugi raz)

local wlaczona = nil -- nil: jeszcze nie wiadomo
local zegar, ostatnio = 0, nil
local glosna, tlo = 0, 1 -- 0–1: wybór gracza i ściszenie
local miejsce, cichoBylo = nil, -9
local chce, chceOd, gra = nil, 0, nil -- utwór, który ma grać; od kiedy; ten, który naprawdę słychać
local utwory = {} -- nazwa → { a gra, b czeka na swoją kolej, od: chwila miksera, w której zaczęła się ta pętla, g: 0–1 w przejściu }
local miejsca = {} -- nazwa → sekunda pętli, na której utwór ucichł

local function idz(x, cel, krok) return if x < cel then math.min(cel, x + krok) else math.max(cel, x - krok) end
local function gladko(x) return x * x * (3 - 2 * x) end
local function glos(a, v) if math.abs(a.Volume - v) > 0.0004 or (v == 0 and a.Volume ~= 0) then a.Volume = v end end
local function ktory(gdzie) -- kraina bez utworu albo z jeszcze niewgranym gra „boisko”
	local n = if gdzie == "plac" or (UTWORY[gdzie] and (NUMERY[gdzie] or "") ~= "") then gdzie else "boisko"
	return if (NUMERY[n] or "") ~= "" then n else nil
end

---------------------------------------------------------------- odtwarzacze
local function odtwarzacz(nazwa, numer)
	local cel = SoundService:FindFirstChild("OgranicznikGry") or SoundService:FindFirstChild("WyjscieMuzyki") -- wspólny ogranicznik całej gry (Dzwiek.luau)
	if not cel then
		cel = Instance.new("AudioDeviceOutput")
		cel.Name, cel.Parent = "WyjscieMuzyki", SoundService
	end
	local a, k = Instance.new("AudioPlayer"), Instance.new("Wire")
	a.Name, a.Asset, a.Volume = nazwa, numer, 0
	k.SourceInstance, k.TargetInstance = a, cel
	a.Parent, k.Parent = SoundService, a
	return a
end
local function usun(n)
	utwory[n].a:Destroy()
	utwory[n].b:Destroy()
	utwory[n] = nil
end
local function wez(n) -- → odtwarzacze utworu; nil: w pamięci są już dwa i oba jeszcze grają
	local ile, wolny = 0, nil
	for nazwa, u in utwory do
		ile += 1
		if not u.od then wolny = nazwa end
	end
	if ile >= 2 then
		if not wolny then return nil end
		usun(wolny)
	end
	local takt = UTWORY[n].petla / UTWORY[n].taktow
	utwory[n] = { a = odtwarzacz("Muzyka_" .. n .. "_1", NUMERY[n]), b = odtwarzacz("Muzyka_" .. n .. "_2", NUMERY[n]), g = 0, petla = UTWORY[n].petla, takt = takt, pewny = false, nast = false }
	return utwory[n]
end

---------------------------------------------------------------- pętla
local function zaplanuj(a, skad, kiedy)
	a:Stop()
	a.Volume, a.TimePosition = 0, skad
	a:Play(kiedy)
end
local function rusz(u, poz, teraz) -- po cichu, takt przed czwórką taktów, na której utwór ucichł: ten takt jest rozbiegiem i melodia wchodzi od swojego początku
	local skad = (math.floor(poz / (4 * u.takt) + 0.01) * 4 * u.takt - u.takt) % u.petla
	u.start, u.skad, u.pewny, u.odch = teraz + ROZRUCH, skad, false, 0
	u.od, u.nast, u.szewOd = u.start - skad, false, nil
	zaplanuj(u.a, skad, u.start)
end
local function zatrzymaj(n, u, teraz)
	if u.pewny then miejsca[n] = (teraz - u.od) % u.petla end
	for _, a in { u.a, u.b } do
		a:Stop()
		glos(a, 0)
	end
	u.od, u.pewny, u.nast, u.szewOd, u.g = nil, false, false, nil, 0
end
local function prowadz(u, teraz, dt, sila) -- jedna klatka pętli; false: odtwarzacz się zgubił (telefon w kieszeni, nagranie wypadło z pamięci) i trzeba ruszyć od nowa
	local koniec, x = u.od + u.petla, 0
	if not u.pewny then
		if teraz > u.start and u.a.IsPlaying and u.a.TimePosition > u.skad + 0.01 then u.pewny = true elseif teraz > u.start + 1.5 then return false end
	elseif not u.a.IsPlaying then
		if not (u.nast and u.b.IsPlaying) then return false end -- przerwa w klatkach zjadła całą zakładkę, ale następny przebieg już gra
	elseif not u.nast then
		u.odch += (u.a.TimePosition - (teraz - u.od) - u.odch) * math.min(1, 3 * dt) -- pojedynczy odczyt bywa spóźniony o klatkę, więc średnia
		if math.abs(u.odch) > 0.045 + dt and teraz > u.start + 1 then -- ruszył spóźniony (u punktualnego błąd odczytu to do 0,02 s i najwyżej jedna klatka): następny przebieg i klaskanie mają pasować do tego, co naprawdę słychać
			u.od -= u.odch
			u.odch, koniec = 0, u.od + u.petla
		end
	end
	if not u.nast and teraz > koniec - ZAPAS and u.b.IsReady then
		u.nast, u.nastStart = true, math.max(koniec, teraz + ROZRUCH)
		zaplanuj(u.b, u.nastStart - koniec, u.nastStart)
	end
	if u.nast then
		if u.szewOd then x = math.min(1, (teraz - u.szewOd) / SZEW)
		elseif teraz > u.nastStart and u.b.IsPlaying and u.b.TimePosition > u.nastStart - koniec + 0.01 then u.szewOd = teraz -- dopiero gdy naprawdę gra
		elseif teraz > u.nastStart + 0.4 then u.nast = false end -- nie ruszył: jeszcze raz, póki trwa zakładka
	end
	glos(u.a, sila * (1 - x)) -- oba grają to samo co do próbki, więc suma jest cały czas równa
	glos(u.b, sila * x)
	if x >= 1 then
		u.a:Stop()
		u.a, u.b, u.od, u.start, u.odch, u.nast, u.szewOd = u.b, u.a, koniec, u.nastStart, 0, false, nil
	end
	return true
end

---------------------------------------------------------------- co klatkę
function M.klatka(gdzie, cicho)
	local t, teraz = os.clock(), SoundService:GetMixerTime()
	local dt = math.min(t - (ostatnio or t), 0.1) -- po długiej klatce głośność nie skacze
	ostatnio = t
	zegar += dt
	if cicho then cichoBylo = zegar
	elseif gdzie and (miejsce == nil or zegar - cichoBylo > 1) then miejsce = gdzie end -- pokaz ze sklepu (WATCH) zabiera gracza na boisko tylko na chwilę: utwór zostaje ten sam
	local cel = if wlaczona and miejsce then ktory(miejsce) else nil
	if cel ~= chce then chce, chceOd = cel, zegar end
	local u = if chce then utwory[chce] else nil
	if chce and not u and (gra == nil or zegar - chceOd > PRZEBIEGA) then u = wez(chce) end
	if u and not u.od and u.a.IsReady and u.b.IsReady then rusz(u, miejsca[chce] or 0, teraz) end
	if u and u.pewny then gra = chce elseif not chce or zegar - chceOd > CZEKAJ then gra = nil end

	glosna = idz(glosna, if wlaczona then 1 else 0, dt / (if wlaczona then WLACZ else WYLACZ))
	tlo = idz(tlo, if cicho then 0 else 1, dt / (if cicho then W_DOL else W_GORE))
	local sila = GLOSNOSC * gladko(glosna) * (CICHO + (1 - CICHO) * gladko(tlo))
	for n, x in utwory do
		x.g = idz(x.g, if n == gra then 1 else 0, dt / PRZEJSCIE)
		if x.od and (x.g <= 0 and n ~= chce or not prowadz(x, teraz, dt, sila * math.sin(x.g * math.pi / 2))) then zatrzymaj(n, x, teraz) end
	end
	if not wlaczona and zegar - chceOd > SPRZATAJ then for n in utwory do usun(n) end end
end
function M.takt(kiedy)
	local u = if gra and gra ~= "plac" then utwory[gra] else nil
	if not u or not u.pewny then return nil end
	local dl = 4 * u.takt
	local ile = (kiedy - u.od) % dl
	return if dl - ile < 0.005 then 0 else ile, dl
end

---------------------------------------------------------------- wybór gracza
local bilet = 0
function M.wlacz(tak) wlaczona = tak == true end
function M.przelacz(zapisz)
	wlaczona = not wlaczona
	bilet += 1
	local moj, tak = bilet, wlaczona
	task.spawn(function()
		task.wait(0.4) -- kto stuka kilka razy pod rząd, wysyła tylko ostatni wybór
		for _ = 1, 3 do
			if bilet ~= moj or zapisz(tak) then return end
			task.wait(2)
		end
	end)
	return wlaczona
end
return M
