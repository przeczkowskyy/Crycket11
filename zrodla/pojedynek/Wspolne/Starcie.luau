--!native
--!optimize 2
-- STARCIE EKRANÓW (prośba Pawła z 24.12.2026): skośna plansza strzelca i skośna plansza bramkarza wjeżdżają na widok gry z boków, a między nimi
-- cały czas widać boisko. Najpierw strzelec (zamach), potem bramkarz (lot piłki), na końcu obaj naraz: siła na planszach, siłowanie na boisku.
-- Komu siła spadnie do zera, tego plansza rozpada się na klocki. Barwy: StylAtaku i StylObrony, godła: Godla, litery: NapisyWspolne.
-- Wszystko (oprócz kotków) jest z klocków i pikseli. Stoi w układzie kamery: x i y w połowach wysokości kadru, d = odległość.
-- Strona `s`: −1 strzelec (lewo), +1 bramkarz (prawo).
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Czas = require(script.Parent.Czas)
local Napisy = require(script.Parent.Napisy)
local Godla = require(script.Parent.Godla)
local gladko, udzial, wyjscie, mix, los, klucze, E = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze, L.E
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, exp, pi, rad, max, min, abs, floor = math.sin, math.cos, math.exp, math.pi, math.rad, math.max, math.min, math.abs, math.floor
local BIEL, CZERN = RGB(255, 255, 255), RGB(0, 0, 0)
local W = {}
W.__index = W
-- PIKSEL PLANSZY: krawędź to rzędy klocków po 7 pikseli, każdy wyższy rząd jest przesunięty o 2 piksele, więc skos sam układa się w schodki
local P, RZAD, SKOK = 0.03, 7, 2
local SKOS = SKOK / RZAD
local PAS = 5 * P -- szerokość ramki z klocków razem z obwódką
local BL = 0.5 -- plansze i portrety stoją dwa razy bliżej kamery i są dwa razy mniejsze: wyglądają tak samo, a nic z boiska przed nie nie wchodzi
local D_TLO, D_SLONCE, D_RAMKA, DN = 7.6 * BL, 7.2 * BL, 1.5, 1.3 -- odległości: tło, tarcza za głową, ramka, napisy
local Y_LICZBA, Y_PASEK, Y_NAZWA, WIERSZ = -0.30, -0.63, -0.825, 0.14 -- WIERSZ: odstęp dwóch wierszy nazwy
local GOL, LICZ, BOJ, PEK = Czas.GOL, Czas.LICZ, Czas.BOJ, Czas.PEK
local PRZ = if GOL then 1 else -1 -- strona przegranego

-- barwy stron: pasy planszy (od krawędzi w głąb), słońce, pismo (lico góra i dół, obwódka góra i dół, tło), błysk
local STYL = { [-1] = require(script.Parent.StylAtaku), [1] = require(script.Parent.StylObrony) }

---------------------------------------------------------------- siły: start to prawdziwa siła gracza i bramkarza; spadają zrywami, ostatni zryw kończy
-- Przegrany schodzi do zera, a zwycięzcy zostaje to, o ile był silniejszy. Kolumny: czas od BOJ, ile zostało przegranemu (1 → 0), ile drogi zrobił zwycięzca (0 → 1).
local PRZEGRYWA = { { 0, 1 }, { 0.35, 0.988 }, { 0.85, 0.949 }, { 1.30, 0.92 }, { 1.72, 0.638 }, { 2.08, 0.447 }, { 2.26, 0.418 }, { 2.46, 0.199 }, { 2.62, 0 } }
local WYGRYWA = { { 0, 0 }, { 0.35, 0.138 }, { 0.85, 0.590 }, { 1.30, 0.705 }, { 1.72, 0.752 }, { 2.08, 0.784 }, { 2.38, 0.915 }, { 2.71, 0.973 }, { 3.0, 1 } }
local MOJE = STYL[-1].SILY and not Czas.SZYBKO and STYL[-1].SILY[if GOL then "Gol" else "Obrona"] or nil -- (opcjonalnie) strzał, w którym szala przechyla się inaczej: własne kolumny, chwile zrywów i wychylenie plansz (StylAtaku.SILY)
if MOJE then PRZEGRYWA, WYGRYWA = MOJE.przegrywa, MOJE.wygrywa end
local TS = 3.0 / (PEK - BOJ) -- zwykły strzał kontra zwykły bramkarz: te same krzywe w ułamku sekundy
local KON = PEK - 0.30 / TS -- od tej chwili przegrany ma zero
local START, KONIEC, SZERTXT = { [-1] = 0, [1] = 0 }, { [-1] = 0, [1] = 0 }, nil
function W.sily(a, o) -- bez liczb: moc ze stylu (podgląd)
	START[-1], START[1] = max(1, a or STYL[-1].moc), max(1, o or STYL[1].moc)
	local wy, prz = START[-PRZ], START[PRZ]
	KONIEC[PRZ], KONIEC[-PRZ] = 0, if wy >= prz then max(1, wy - prz) else 0.339 * wy
	SZERTXT = nil
end
W.sily()
W.ZRYWY = if MOJE then MOJE.zrywy else { BOJ + 0.55 / TS, BOJ + 1.52 / TS, BOJ + 2.45 / TS } -- chwile, w których ktoś pcha najmocniej
local function sila(s, t)
	local e = (t - BOJ) * TS
	if s == PRZ then return max(0, START[s] * klucze(PRZEGRYWA, e, 2)) end
	return mix(START[s], KONIEC[s], math.clamp(klucze(WYGRYWA, e, 2), 0, 1))
end
W.sila = sila

W.ASP = nil -- próba innych proporcji ekranu
local function ekran()
	if W.ASP then return W.ASP end
	local e = workspace.CurrentCamera.ViewportSize
	return math.clamp(e.X / max(1, e.Y), 1.33, 2.3)
end

local WEJ = { [-1] = { 0.62, 2.70 }, [1] = { 3.20, 4.80 } } -- zapowiedź: wjazd i zjazd
local WALKA_OD = { [-1] = 5.20, [1] = 5.34 } -- wjazd na starcie
if Czas.SZYBKO then WEJ, WALKA_OD = { [-1] = { 99, 99 }, [1] = { 99, 99 } }, { [-1] = 0.08, [1] = 0.55 } end -- bez zapowiedzi: od razu plansze z liczbami
local SZW, PRZERWA, ZASIEG = 0.70, 0.40, 0.17 * (MOJE and MOJE.zasieg or 1) -- szerokość zapowiedzi, pół przerwy w starciu i jej największe przesunięcie (w połowach szerokości kadru)
-- krawędź na środku wysokości, czas od wjazdu i faza (1 zapowiedź, 2 starcie); nil, gdy planszy nie ma
local function krawedz(s, t, asp)
	local z = WEJ[s]
	if t < WALKA_OD[s] then
		if t <= z[1] or t >= z[2] + 0.30 then return nil end
		local w = t - z[1]
		local ile = mix(-0.75, SZW * asp + 0.02 * w, wyjscie(udzial(0, 0.30, w), 4))
		ile = mix(ile, -0.75, udzial(z[2], z[2] + 0.30, t) ^ 2)
		return s * (asp - ile), w, 1
	end
	if t > PEK + 0.60 then return nil end
	local a, b = sila(-1, t), sila(1, t)
	local r = (a - b) / max(1, a + b)
	local e = ZASIEG * asp * math.tanh(3 * r) / math.tanh(3) * gladko(BOJ - 0.1, BOJ + 0.25 / TS, t)
	e += gladko(BOJ - 0.4, BOJ, t) * (0.010 * sin(t * 41) + 0.007 * sin(t * 67 + 1))
	for i, zr in W.ZRYWY do
		local q = t - zr
		if q > 0 then e += 0.07 * exp(-9 * q) * sin(33 * q) * (if i == 2 then -PRZ else PRZ) end
	end
	e += s * PRZERWA * asp
	local w = t - WALKA_OD[s]
	local q = max(0, w - 0.28)
	e += s * (0.75 + asp * (1 - PRZERWA)) * (1 - wyjscie(udzial(0, 0.28, w), 3)) - s * 0.10 * exp(-11 * q) * sin(30 * q)
	if t > PEK then e = mix(e, s * (asp + 0.75), gladko(PEK + 0.10, PEK + 0.56, t)) end
	return e, w + 3, 2 -- +3: twarz i oczy są już otwarte
end

---------------------------------------------------------------- siatki
-- Pole (i, j) w pikselach P; zero to krawędź na środku wysokości, i w prawo, j w górę. Ile pikseli w głąb swojej strony leży to pole (−1: tuż przed krawędzią):
local function wGlab(s, i, j)
	local sch = SKOK * (j // RZAD) + 1
	return if s > 0 then i - sch else sch - 1 - i
end
local function obraz(nx, ny, f, polowa) -- płaski rysunek: f(i, j) od środka → barwa z ekranu
	return L.plaskorzezba(nx, nx * P / 2, function(x, y)
		local c = f(floor(x / P + 0.01), floor(y / P + 0.01))
		return if c then E(c) else nil, 0
	end, { ny = ny, tyl = false, polowa = polowa or max(nx, ny) * P / 2 })
end
local GLAB = 74 -- ile pikseli w głąb sięga plansza: na najszerszym telefonie zostaje zapas na wstrząsy
local WYS = 6 * RZAD -- połowa wysokości planszy
local SZER = 2 * (GLAB + 12)
local function tlo(s) -- spokojne pasy równoległe do krawędzi
	local p = STYL[s].pasy
	local a, b = p[3][2], p[3][2]:Lerp(p[4][2], 0.55)
	return obraz(SZER, 2 * WYS, function(i, j)
		local q = wGlab(s, i, j)
		if q < 1 or q >= GLAB then return nil end
		return if q < 9 then p[2][2] elseif (q - 9) // 9 % 2 == 0 then a else b
	end)
end
local OKRES = 12 * RZAD -- wzór smug powtarza się co tyle pikseli w pionie
local function smugi(s) -- kilka jaśniejszych schodków sunie wzdłuż pasów
	local p = STYL[s].pasy
	local jasna, blada = p[2][2]:Lerp(p[3][2], 0.35), p[3][2]:Lerp(p[2][2], 0.35)
	local lista = {}
	for n = 1, 6 do lista[n] = { 11 + (n * 5) % 7 * 7 + n % 3, (n * 5) % 12, 2 + n % 2, 1 + n % 2, if n % 2 == 0 then jasna else blada } end
	return obraz(162, 2 * OKRES, function(i, j)
		local q = wGlab(s, i, j)
		if q < 11 or q > 56 then return nil end
		local r = j // RZAD % 12
		for _, x in lista do
			if q >= x[1] and q < x[1] + x[4] and (r - x[2]) % 12 < x[3] then return x[5] end
		end
		return nil
	end)
end
local COKOL = -17 -- górny piksel cokołu z nazwą
-- Ramka: słupek z klocków wzdłuż krawędzi, a u dołu cokół pod nazwę: ciemna płyta z listwą i wypustkami
local function ramka(s)
	local st = STYL[s]
	local lico, jasny, ciemny, obwodka = st.pismo[3], st.pasy[1][2], st.pismo[4], st.pismo[5]
	local plyta = st.pismo[5]:Lerp(st.pasy[4][2], 0.35)
	local function pole(i, j)
		local q = wGlab(s, i, j)
		if q < 0 or q >= GLAB then return nil end
		if q < 4 then
			local y, zLewej = j % RZAD, if s > 0 then q else 3 - q -- światło pada z lewej u góry
			if y == 0 then return ciemny end
			if y == RZAD - 1 or zLewej == 0 then return jasny end
			return if y == 1 or zLewej == 3 then lico:Lerp(ciemny, 0.5) else lico
		end
		if q == 4 then return if j <= COKOL then obwodka else nil end
		if j > COKOL + 1 then return nil end
		local k = (i + 200) % 11
		if j == COKOL + 1 then return if k >= 4 and k <= 6 then jasny else nil end -- wypustka
		if j < COKOL - 2 then return if j == COKOL - 3 then obwodka else plyta end
		if k == 0 or j == COKOL - 2 then return ciemny end
		return if j == COKOL then jasny else lico
	end
	return obraz(SZER, 2 * WYS, function(i, j)
		local q = wGlab(s, i, j)
		if q < -4 or q > 6 and j > COKOL + 3 then return nil end
		local c = pole(i, j)
		if c then return c end
		for a = -1, 1 do for b = -1, 1 do if pole(i + a, j + b) then return obwodka end end end
		return nil
	end)
end
local function tarcza(s) -- kanciaste słońce za głową, promień 1
	local c = STYL[s].slonce
	return L.plaskorzezba(38, 1, function(x, y)
		local r = math.sqrt(x * x + y * y)
		return if r > 1 then nil elseif r > 0.86 then E(c[2]) else E(c[1]:Lerp(c[2], if r > 0.62 then 0.5 else 0.18)), 0
	end, { tyl = false })
end
local function godlo(s) -- rysunek 16 × 16 w ramce z klocków z wypustkami; bok 1
	local st = STYL[s]
	local g = Godla[st.NAZWA] or Godla["Plain Kick"]
	local barwy = { ["."] = Color3.fromHex(g.tlo) }
	for z, h in g.b do barwy[z] = Color3.fromHex(h) end
	local function pole(i, j) -- od lewego dolnego rogu ramki; ramka ma 20 pól
		if i >= 2 and i < 18 and j >= 2 and j < 18 then return barwy[g.r[18 - j]:sub(i - 1, i - 1)] end
		if i >= 0 and i < 20 and j == 20 then return if i % 7 >= 2 and i % 7 <= 4 then st.pasy[1][2] else nil end
		if i < 0 or j < 0 or i >= 20 or j >= 20 or ((i == 0 or i == 19) and (j == 0 or j == 19)) then return nil end
		return if j == 19 or i == 0 then st.pasy[1][2] elseif j == 0 or i == 19 then st.pismo[4] else st.pismo[3]
	end
	return L.plaskorzezba(24, 0.5, function(x, y)
		local i, j = floor(x * 24 + 10.01), floor(y * 24 + 10.01)
		local c = pole(i, j)
		if c then return E(c), 0 end
		for a = -1, 1 do for b = -1, 1 do if pole(i + a, j + b) then return E(st.pismo[5]), 0 end end end
		return nil
	end, { tyl = false })
end
local segment -- klocek paska siły: szary wzór 1 × 3/8, barwę daje część
local function nowySegment()
	return L.plaskorzezba(8, 0.5, function(x, y)
		local v = if x > 0.37 then 0.55 elseif y > 0.12 then 1 elseif y < -0.12 then 0.62 else 0.84
		return Color3.new(v, v, v), 0
	end, { ny = 3, tyl = false })
end

local ZNAKI = { "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "K", "M", "B", "T", "Q", "A", "I" }
local ILE = { ["."] = 1, K = 1, M = 1, B = 1, T = 1, Q = 1, A = 1, I = 1 } -- cyfra może się powtórzyć cztery razy
-- D-252: ten sam zapis co wspolne/Liczby.luau (od 10 000 litera i najwyżej cztery cyfry, ucięte w dół), więc plansza i ekran gry pokazują to samo.
-- W czasie odliczania zera na końcu zostają („12.00K”), żeby liczba nie skakała na boki.
local LITERY = { "K", "M", "B", "T", "QA", "QI" }
local function tekst(n, stoi)
	n = floor(n + 1e-6)
	if n < 10000 then return tostring(n) end
	local r = 1
	while r < #LITERY and n >= 10 ^ ((r + 1) * 3) do r += 1 end
	local v = n / 10 ^ (r * 3)
	local m = if v >= 1000 then 0 elseif v >= 100 then 1 elseif v >= 10 then 2 else 3
	local w = string.format("%." .. m .. "f", min(floor(v * 10 ^ m + 1e-9) / 10 ^ m, if m > 0 then 10 ^ (4 - m) - 10 ^ -m else math.huge))
	if stoi and m > 0 then w = (w:gsub("0+$", "")):gsub("%.$", "") end
	return w .. LITERY[r]
end
W.tekst = tekst

---------------------------------------------------------------- budowa
local SEG, ILE_OKR = 8, 8 -- klocków w pasku siły i kostek w odpryskach (na stronę)
function W.nowe(dom, kotA, kotB)
	local s = setmetatable({ dom = dom, st = {} }, W)
	local function folder(nazwa)
		local f = Instance.new("Folder")
		f.Name = nazwa
		return f
	end
	s.g, s.z, s.w = folder("Starcie"), folder("Pekniecie"), folder("Wynik")
	local o = Instance.new("Part")
	o.Name, o.Anchored, o.CanCollide, o.CanQuery, o.Transparency, o.Size = "KotwicaStarcia", true, false, false, 1, V3(1, 1, 1)
	o.CFrame, o.Parent = CFrame.identity, s.g
	local function daj(m, nazwa, gdzie)
		m.Name, m.Transparency, m.Parent = nazwa, 1, gdzie or s.g
		return { m = m, b = m.Size }
	end
	local function kostki(n, nazwa, gdzie)
		local w = {}
		for i = 1, n do w[i] = daj(L.kopia("kostka", s.g), nazwa .. i, gdzie) end
		return w
	end
	segment = segment or nowySegment()
	for _, z in { -1, 1 } do
		local st, l = STYL[z], if z < 0 then "A" else "B"
		local b = { styl = st, cz = {} }
		local function dodaj(m, nazwa) -- wszystko, co gaśnie razem z planszą
			local x = daj(m, nazwa .. l)
			table.insert(b.cz, x)
			return x
		end
		b.tlo, b.smugi, b.slonce, b.ramka, b.godlo = dodaj(tlo(z), "Plansza"), dodaj(smugi(z), "Smugi"), dodaj(tarcza(z), "Slonce"), dodaj(ramka(z), "Ramka"), dodaj(godlo(z), "Godlo")
		b.fp = folder("Portret" .. l)
		b.fp.Parent = s.g
		b.portret = Kot.nowy(b.fp, BL, if z < 0 then kotA else kotB)
		b.nazwa = {}
		for i, slowo in st.NAZWA:upper():split(" ") do
			local m, sz = Napisy.slowo(slowo, st.pismo)
			b.nazwa[i] = { n = dodaj(m, "Nazwa" .. i), sz = sz }
		end
		if Napisy[l .. "KANA"] then b.kana, b.kanaSz = dodaj(Mix.napis(Napisy[l .. "KANA"], st.pismo), "Kana"), Napisy[l .. "KANA"].szer end
		b.podpis = dodaj(Napisy.slowo(if z < 0 then Napisy.ATAK else Napisy.OBRONA, st.pismo), "Podpis")
		b.cyfry = {} -- tyle sztuk każdego znaku, ile może stać w jednej liczbie
		for _, zn in ZNAKI do
			local wz = Napisy.slowo(zn, st.pismo, { gesto = 2 })
			b.cyfry[zn] = {}
			for p = 1, ILE[zn] or 4 do b.cyfry[zn][p] = dodaj(if p == 1 then wz else wz:Clone(), "Cyfra" .. p .. "_" .. zn) end
		end
		b.koryto, b.ubytek, b.pasek = dodaj(L.kopia("kostka", s.g), "Koryto"), dodaj(L.kopia("kostka", s.g), "Ubytek"), {}
		b.koryto.m.Color, b.ubytek.m.Color = E(st.pasy[4][2]:Lerp(CZERN, 0.35)), E(st.blysk[1])
		b.podklad = dodaj(L.kopia("kostka", s.g), "Podklad") -- ciemna płytka pod całą liczbą: bez niej nad kropką prześwitywał portret i „199.2K” czytało się „199!2K”
		b.podklad.m.Color = E(st.pismo[5])
		b.sila = st.pismo[3]:Lerp(st.pismo[1], 0.25)
		for i = 1, SEG do b.pasek[i] = dodaj(segment:Clone(), "Sila" .. i) end
		b.odpr = {}
		for i = 1, ILE_OKR do
			b.odpr[i] = dodaj(L.kopia("kostka", s.g), "Odprysk" .. i)
			b.odpr[i].m.Color = E(if i % 2 == 0 then st.pismo[3] else st.pasy[1][2])
		end
		b.oczy = { dodaj(L.kopia("krzyz", s.g), "Blysk1"), dodaj(L.kopia("krzyz", s.g), "Blysk2") }
		for _, x in b.oczy do x.m.Color = E(st.sw:Lerp(BIEL, 0.6)) end
		b.lampa = L.zaczep(o)
		b.sw = Instance.new("PointLight")
		b.sw.Color, b.sw.Shadows, b.sw.Range, b.sw.Brightness, b.sw.Parent = RGB(255, 230, 204), false, 8, 0, b.lampa
		s.st[z] = b
	end

	-- PĘKNIĘCIE: plansza przegranego zamienia się w jasne klocki, które rozlatują się razem z zerem
	s.mur = kostki(60, "Klocek", s.z)
	s:_mur()
	s.zero = kostki(10, "Zero", s.z)
	local n = 0
	for x = 0, 2 do
		for y = 0, 3 do
			if x ~= 1 or y == 0 or y == 3 then
				n += 1
				s.zero[n].x, s.zero[n].y, s.zero[n].m.Color = (x - 1) * 0.25, (y - 1.5) * 0.25, E(if y > 1 then RGB(255, 142, 104) else RGB(226, 78, 62))
			end
		end
	end
	s:_napisWyniku()
	return s
end
function W:_mur() -- barwy klocków, na które pęka plansza przegranego: { spokojna, na początku }
	local st = STYL[PRZ]
	self.murB = {}
	for i, k in self.mur do
		local r, kol = (i - 1) // 5, (i - 1) % 5
		k.j, k.q = r - 6, (kol + (if r % 2 == 0 then 0.5 else 0)) * 10 -- rząd od środka; piksele w głąb; co drugi rząd przesunięty jak w murze
		local c = if kol == 0 then st.pismo[3] else st.pasy[if (kol + r) % 4 == 0 then 1 elseif (kol + r) % 4 == 2 then 4 elseif r % 2 == 0 then 2 else 3][2] -- tony planszy, co czwarty klocek jasny
		self.murB[i] = { E(c), E(c:Lerp(st.pasy[1][2], 0.25)) }
	end
end
function W:_napisWyniku() -- jeden wielki napis nad boiskiem
	local txt = if GOL then Napisy.GOL else Napisy.OBRONIONE
	local m = Napisy.slowo(txt, STYL[-PRZ].pismo, { gesto = 2, wypustki = true })
	m.Name, m.Transparency, m.Parent = "Wynik", 1, self.w
	self.wynik, self.wszer = { m = m, b = m.Size }, Napisy.szer(txt)
end
-- Starcie z drugim wynikiem na tych samych planszach (Skladanka.drugi): nowe są tylko barwy muru i napis wyniku. `kot`: moduł kotka z tej pary, rusza portretami
function W.drugie(x, kot)
	x:_dogrywka()
	local s = setmetatable(table.clone(x), W) -- razem ze wspólnymi napisami dogrywki
	s.st, s.w = {}, Instance.new("Folder")
	s.w.Name = "Wynik"
	for z, b in x.st do
		s.st[z] = table.clone(b)
		s.st[z].portret = setmetatable(table.clone(b.portret), kot)
	end
	s:_mur()
	s:_napisWyniku()
	return s
end
-- DOGRYWKA „TAP TAP TAP!!!”: słowa z klocków między planszami, u góry. Rządzi nimi gra (init.client): `stan` = { faza = "tap" | "moc" | "slabo", t = sekundy prawdziwe od początku fazy,
-- stuk = sekundy od ostatniego stuknięcia, znika = 0–1 } albo nil. Jedna tabela dla obu wyników tej samej pary, więc zamiana w środku sceny niczego nie przerywa.
local ZLOTE = { RGB(255, 252, 226), RGB(255, 208, 66), RGB(238, 132, 40), RGB(176, 74, 34), RGB(38, 26, 78) }
local SPOKOJNE = { RGB(250, 250, 255), RGB(176, 206, 255), RGB(104, 130, 232), RGB(70, 70, 176), RGB(38, 26, 78) }
-- faza → wiersze słów; każde słowo podskakuje osobno
local SLOWA = {
	tap = { barwy = ZLOTE, wiersze = { { "TAP", "TAP" }, { "TAP", "!!!" } } },
	moc = { barwy = ZLOTE, wiersze = { { "POWER" }, { "UP!" } } },
	slabo = { barwy = SPOKOJNE, wiersze = { { "SO" }, { "CLOSE!" } } },
}
local ODSTEP_SLOW = 0.42 -- między słowami, w wysokościach litery
function W:_dogrywka()
	local d = { stan = nil, f = Instance.new("Folder"), slowa = {} }
	d.f.Name = "Dogrywka"
	local wzory = {}
	for faza, opis in SLOWA do
		local lista = {}
		for w, wiersz in opis.wiersze do
			local caly = -ODSTEP_SLOW
			for _, s in wiersz do caly += Napisy.szer(s) + ODSTEP_SLOW end
			local x = -caly / 2
			for _, s in wiersz do
				local sz = Napisy.szer(s)
				local k = s .. faza
				local m = if wzory[k] then wzory[k]:Clone() else Napisy.slowo(s, opis.barwy, { gesto = 2, wypustki = true })
				wzory[k] = m
				m.Name, m.Transparency, m.Parent = "Tap", 1, d.f
				table.insert(lista, { m = m, b = m.Size, x = x + sz / 2, w = w, caly = caly })
				x += sz + ODSTEP_SLOW
			end
		end
		d.slowa[faza] = lista
	end
	self.dog = d
end

---------------------------------------------------------------- jedna chwila
local function widac(x, jest)
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	return jest
end
local function poloz(x, cf, sx, sy, sz) -- rozmiar w studach; zapisuje go tylko wtedy, gdy się zmienił
	if not widac(x, sx > 1e-4 and sy > 1e-4) then return end
	if x.sx ~= sx or x.sy ~= sy then
		x.sx, x.sy = sx, sy
		x.m.Size = V3(sx, sy, sz or 0.004)
	end
	L.stan(x.m, cf)
end
local function napis(x, cf, u) poloz(x, cf, x.b.X * u, x.b.Y * u) end -- u: studów na jednostkę siatki
local function wbicie(t0, t) -- wielkość przy wbijaniu się napisu: z dużej do 1 z odbiciem; 0 = jeszcze go nie ma
	local x = udzial(t0 - 0.13, t0, t)
	if x <= 0 then return 0 end
	local e = max(0, t - t0)
	return (1 + 1.1 * (1 - x) ^ 1.6) * (1 + 0.16 * exp(-13 * e) * sin(40 * e))
end

function W:ustaw(t, C, tg)
	local asp = ekran()
	local eA, wA, fA = krawedz(-1, t, asp)
	local eB, wB, fB = krawedz(1, t, asp)
	local jestPlansza = eA ~= nil or eB ~= nil
	self.g.Parent = if jestPlansza then self.dom else nil
	local peka = t > PEK - 0.10 and t < PEK + 0.95
	self.z.Parent = if peka then self.dom else nil
	self:_wynik(t, C, tg)
	if self.dog then self:_tap(C, tg, asp) end
	if not (jestPlansza or peka) then return nil end

	-- drżenie całego obrazu: wbijane napisy, zrywy i pęknięcie
	local dx, dy = 0, 0
	local function wstrzas(t0, moc)
		local e = t - t0
		if e > 0 and e < 1 then
			dx += moc * 0.6 * exp(-11 * e) * sin(47 * e + t0)
			dy -= moc * exp(-11 * e) * sin(52 * e)
		end
	end
	for _, s in { -1, 1 } do
		for i = 0, 3 do wstrzas(WEJ[s][1] + 0.42 + 0.08 * i, 0.016) end
		wstrzas(WALKA_OD[s] + 0.26, 0.045)
	end
	wstrzas(LICZ, 0.030)
	wstrzas(LICZ + 0.15, 0.030)
	for _, z in self.ZRYWY do wstrzas(z, 0.045) end
	wstrzas(PEK, 0.075)
	local function PK(x, y, d) return V3((x + dx) * tg * d, (y + dy) * tg * d, -d) end
	local function N(x, y, d, kat) return C * CF(PK(x, y, d)) * CFrame.Angles(0, 0, rad(kat or 0)) end -- środek rysunku na planszy
	if peka then self:_peka(t, tg, asp, N) end
	-- eA, eB, M: dla skilli, które stawiają coś na krawędzi planszy
	local walka, zryw = gladko(Czas.WALKA, BOJ, t), 0
	for _, z in self.ZRYWY do if t > z - 0.05 then zryw = max(zryw, gladko(z - 0.05, z, t) * exp(-6 * max(0, t - z))) end end
	local uk = { M = function(x, y, d) return C * PK(x, y, d) end, ks = asp / 1.78, asp = asp, eA = eA or -(asp + 0.75), eB = eB or asp + 0.75, walka = walka, zryw = zryw }
	if not jestPlansza then return uk end

	for _, s in { -1, 1 } do
		local b = self.st[s]
		local e, w, faza = if s < 0 then eA else eB, if s < 0 then wA else wB, if s < 0 then fA else fB
		local jest = e ~= nil and not (s == PRZ and t >= PEK)
		b.fp.Parent = if jest then self.g else nil
		if not jest then
			for _, x in b.cz do widac(x, false) end
			b.sw.Brightness = 0
			continue
		end
		-- 1. tło i ramka jadą sztywno z krawędzią; smugi suną wzdłuż schodków, strony lecą w przeciwne kierunki
		napis(b.tlo, N(e, 0, D_TLO), tg * D_TLO)
		napis(b.ramka, N(e, 0, D_RAMKA), tg * D_RAMKA)
		local y = -s * ((0.9 * w) % (OKRES * P) - OKRES * P / 2)
		napis(b.smugi, N(e + SKOS * y, y, D_TLO - 0.03), tg * (D_TLO - 0.03))
		-- 2. twarz: na środku swojej części, przegrany zjeżdża z ekranu razem z krawędzią
		local wid = asp - s * e -- ile kadru ma ta strona
		local wygr, prze = gladko(0.62, 0.78, wid / asp), gladko(0.58, 0.42, wid / asp) -- rośnie, gdy wygrywa
		local px = e + s * max(0.50 * wid, 0.50 * uk.ks)
		local wjazd = 1 - wyjscie(udzial(0.02, 0.42, w), 4)
		px += s * 1.6 * wjazd
		local napor = walka * (0.012 * sin(t * 37 + s) + 0.008 * sin(t * 61))
		local py, pd = 0.27 - 0.03 * prze, (mix(5.65, 5.10, wygr) + 0.5 * wjazd) * BL
		local otw = gladko(0.44, 0.56, w)
		local gl = C * CF(PK(px + napor - s * 0.05 * walka * (1 - prze), py + 0.6 * napor, pd))
			* CFrame.Angles(0, pi + rad(-s * (20 + 8 * walka)), 0) * CFrame.Angles(rad(mix(-10, 1, otw) - 6 * walka + 12 * prze), 0, rad(-s * (3 + 5 * walka) + 0.8 * sin(w * 2.2)))
		b.portret:portret(gl, w, otw, -22 * walka * (0.4 + 0.6 * prze), max(0.55 * walka, prze), walka, if s < 0 then "Left" else "Right")
		napis(b.slonce, N(px + s * 0.10, py + 0.20, D_SLONCE), 0.58 * (1 + 0.015 * sin(w * 2.6)) * wyjscie(udzial(0.14, 0.46, w), 3) * tg * D_SLONCE)
		do -- błysk otwartych oczu: dwa krzyżyki z pikseli
			local eb = w - 0.49
			local k = gladko(-0.03, 0.09, eb) * (1 - gladko(0.12, 0.5, eb))
			for i, x in b.oczy do
				local q = gl * (V3(if i == 1 then 0.62 else -0.62, 0.42, -1.0) * BL)
				poloz(x, CF(q) * C.Rotation, 0.42 * BL * k, 0.42 * BL * k, 0.05)
			end
			b.sw.Brightness = 0.40 * gladko(0.10, 0.32, w) + 0.9 * (if eb > 0 then exp(-5 * eb) else 0) + 0.35 * zryw
			b.lampa.CFrame = CF(uk.M(px - s * 0.5, 0.5, 1.6 * BL))
		end
		-- 3. godło na ramce i nazwa na cokole
		local u = tg * DN
		local sk = if faza == 1 then wbicie(WEJ[s][1] + 0.42, t) else 1
		napis(b.godlo, N(e + SKOS * 0.68 + s * PAS / 2, 0.68, DN - 0.03, -14 * max(0, sk - 1)), 0.36 * sk * tg * (DN - 0.03))
		local skad = s * min(s * e, (if faza == 1 then 1 - SZW elseif t < BOJ then PRZERWA else PRZERWA + ZASIEG) * asp + 0.05) -- dalej plansza już tylko zjeżdża: napisy jadą z nią sztywno, zamiast się kurczyć
		local function miejsce(yy, m) -- środek i szerokość wolnego miejsca na wysokości yy: od brzegu ekranu do ramki; m: margines
			local a, c = s * (asp - (m or 0.06)), skad + SKOS * yy + s * (PAS + (m or 0.04))
			return (a + c) / 2 + e - skad, max(0.30, s * (a - c))
		end
		local nazT = if faza == 1 then WEJ[s][1] + 0.34 else -9
		local od = s * 2.4 * (1 - wyjscie(udzial(nazT, nazT + 0.26, t), 4))
		local _, wolne = miejsce(Y_NAZWA - WIERSZ / 2, 0.015)
		local h = 0.125
		for _, x in b.nazwa do h = min(h, wolne / x.sz) end
		for i, x in b.nazwa do -- na wąskiej planszy maleją litery razem z odstępem, więc nazwa dalej jest jednym napisem
			local yy = Y_NAZWA + (1.5 - i) * WIERSZ * h / 0.125
			napis(x.n, N((miejsce(yy, 0.015)) + od, yy, DN - 0.002 * i), if t <= nazT then 0 else h * u) -- każdy wiersz trochę bliżej: na wspólnej głębokości obrys pierwszego urywał górę liter drugiego
		end
		-- 4. pasek siły w listwie cokołu: przy zapowiedzi stoi w nim japońskie czytanie nazwy
		local sp, dl = miejsce(Y_PASEK)
		local wp = 3 * P -- wysokość paska
		poloz(b.koryto, N(sp, Y_PASEK, DN + 0.04), (dl + P) * tg * (DN + 0.04), (wp + P) * tg * (DN + 0.04), 0.002)
		if b.kana then
			local xk = wyjscie(udzial(nazT + 0.12, nazT + 0.32, t), 4)
			napis(b.kana, N(sp, Y_PASEK, DN), if faza == 2 then 0 else min(0.090, dl / b.kanaSz) * u * xk)
		end
		local tl = if Czas.SZYBKO then WALKA_OD[s] + 0.26 else (if s < 0 then LICZ else LICZ + 0.15) - 1.05
		local calosc = max(START[-1], START[1])
		local pelny = if faza == 2 then wyjscie(udzial(tl - 0.25, tl + 0.15, t), 3) else 0
		local ile = SEG * pelny * sila(s, t) / calosc
		local brzeg, klocek = sp + s * dl / 2, dl / SEG
		local spada = min(1, (sila(s, t - 0.06) - sila(s, t + 0.02)) / (0.105 * START[s] * max(1, TS / 2))) -- jak szybko spada siła: liczba dygocze (u przegranego czerwienieje), pasek jaśnieje
		for i, x in b.pasek do
			local q = math.clamp(ile - i + 1, 0, 1)
			poloz(x, N(brzeg - s * (i - 1 + q / 2) * klocek, Y_PASEK, DN), q * klocek * u, wp / 0.375 * u)
			x.m.Color = E(b.sila:Lerp(b.styl.blysk[1], 0.5 * spada))
		end
		local ile0 = SEG * pelny * sila(s, t - 0.22 / TS ^ 0.5) / calosc -- jasny ślad po tym, co właśnie ubyło
		poloz(b.ubytek, N(brzeg - s * (ile + ile0) / 2 * klocek, Y_PASEK, DN + 0.01), max(0, ile0 - ile) * klocek * u, wp * u, 0.002)
		-- 5. siła: wielka liczba nad cokołem
		local skL = if faza == 2 then wbicie(tl, t) else 0
		local tk = floor(t * 24) / 24
		local n = sila(s, tk)
		local txt = tekst(n, tk <= BOJ or (tk - BOJ) * TS >= 3)
		local caly = Napisy.szer(txt)
		SZERTXT = SZERTXT or { [-1] = Napisy.szer(tekst(START[-1])), [1] = Napisy.szer(tekst(START[1])) } -- krótsza liczba nie rośnie w trakcie odliczania
		local sr, wolneL = miejsce(Y_LICZBA)
		local zero = if n <= 0 then 1 else 0
		local h0 = min(0.29 * (1 + 0.08 * wygr), (wolneL - 0.04) / max(caly, SZERTXT[s], 1.1))
		local hl = h0 * (1 + 0.05 * spada + zero * 0.10 * abs(sin((t - KON) * 16))) * skL
		sr += 0.010 * spada * sin(t * 83 + s)
		local yl = Y_LICZBA + 0.012 * spada * sin(t * 71)
		local x0 = sr - caly * hl / 2
		local barwa = BIEL:Lerp(RGB(255, 96, 70), if s == PRZ then max(0.9 * gladko(0.3, 0.9, spada), 0.9 * zero) else 0)
		local dog = self.dog and self.dog.stan
		if dog and s < 0 then -- stukanie: liczba gracza podskakuje przy każdym stuknięciu, a po dobiciu zostaje większa i złota
			local puls = exp(-9 * dog.stuk)
			local moc = if dog.faza == "moc" then exp(-2.2 * dog.t) else 0
			hl *= 1 + 0.09 * puls + 0.07 * moc
			yl += 0.018 * puls
			barwa = BIEL:Lerp(RGB(255, 226, 92), max(0.55 * puls, if dog.faza == "moc" then 1 else 0) * (1 - (dog.znika or 0)))
			x0 = sr - caly * hl / 2
		end
		local uzyte, razy = {}, {}
		if hl > 0 then
			for i = 1, #txt do
				local zn = txt:sub(i, i)
				razy[zn] = (razy[zn] or 0) + 1
				local c = b.cyfry[zn][razy[zn]]
				uzyte[c] = true
				napis(c, N(x0 + (Napisy.krok(zn) - 0.125) * hl / 2, yl, DN - 0.0002 * i), hl * u)
				c.m.Color = barwa
				x0 += Napisy.krok(zn) * hl
			end
		end
		poloz(b.podklad, N(sr, yl - 0.02 * hl, DN + 0.003), caly * hl * tg * (DN + 0.003), 1.2 * hl * tg * (DN + 0.003), 0.002)
		for _, p in b.cyfry do for _, c in p do if not uzyte[c] then widac(c, false) end end end
		local kp = math.clamp(h0 / 0.22, 0.75, 1)
		napis(b.podpis, N(sr, Y_LICZBA + h0 / 2 + 0.08 * kp, DN - 0.01), if faza == 2 then 0.085 * kp * u * wyjscie(udzial(tl - 0.1, tl + 0.12, t), 3) else 0)
		-- 6. odpryski: gdy wbija się liczba i przy każdym zrywie (z końca paska)
		local od_, ox, oy = tl, sr, Y_LICZBA
		for _, z in self.ZRYWY do if t > z then od_, ox, oy = z, brzeg - s * ile * klocek, Y_PASEK end end
		local ee = t - od_
		for i, k in b.odpr do
			local a, c = los(i, 171), los(i, 172)
			local q = if faza == 2 then ee / (0.42 + 0.22 * a) else 0
			local bok = if q <= 0 or q >= 1 then 0 else (0.034 + 0.026 * c) * min(1, q * 10) * (1 - gladko(0.45, 1, q)) * u
			local f, r = (i - 1 + a) / ILE_OKR * pi, (0.20 + 0.18 * c) * wyjscie(q, 3) -- tylko w górę: pod spodem jest nazwa
			poloz(k, N(ox + cos(f) * r * 1.3, oy + sin(f) * r - 0.16 * q * q, DN + 0.03, 40 * (a - 0.5) * q), bok, bok, bok) -- za liczbą, żeby jej nie zasłaniały
		end
	end
	return uk
end

-- Pęknięcie: od krawędzi w głąb wyskakują jasne klocki i zakrywają planszę przegranego, potem razem z zerem lecą w głąb jego strony.
function W:_peka(t, tg, asp, N)
	local e = krawedz(PRZ, min(t, PEK), asp)
	local d0, ee = 1.12, t - PEK
	for i, k in self.mur do
		local a, b, c = los(i, 211), los(i, 212), los(i, 213)
		local q = k.q * P -- w głąb
		local h = 1 - exp(-3.4 * max(0, ee - 0.05 * q))
		local wlk = gladko(PEK - 0.10 + 0.03 * q, PEK - 0.05 + 0.03 * q, t) * (1 - gladko(0.22 + 0.15 * a, 0.52 + 0.28 * b, ee))
		local d = d0 + (0.2 + 1.2 * c) * h
		local x, y = e + (k.j + 0.5) * SKOK * P + PRZ * (q + 5 * P + (0.15 + 0.8 * b) * h), (k.j + 0.5) * RZAD * P * (1 + 0.5 * h) + 0.25 * a * h - 0.9 * max(0, ee) ^ 2
		local u = wlk * tg * mix(d0, d, 0.5)
		poloz(k, N(x, y, d) * CFrame.Angles((a - 0.5) * 4 * h, (b - 0.5) * 4 * h, (c - 0.5) * 3 * h), (10 - 0.7) * P * u, (RZAD - 0.7) * P * u, 4 * P * u)
		k.m.Color = self.murB[i][2]:Lerp(self.murB[i][1], gladko(0, 0.10, ee))
	end
	local x0 = (e + SKOS * Y_LICZBA + PRZ * (PAS + 0.04) + PRZ * (asp - 0.06)) / 2
	for i, k in self.zero do
		local a, b = los(i, 221), los(i, 222)
		local h = 1 - exp(-3 * max(0, ee))
		local u = 0.29 * tg * (DN - 0.25) * (if ee < 0 then 0 else 1 - gladko(0.20 + 0.12 * a, 0.62, ee))
		poloz(k, N(x0 + 0.29 * k.x + (k.x * 1.6 - PRZ * 0.25) * h, Y_LICZBA + 0.29 * k.y + (k.y * 1.4 + 0.35 + 0.2 * b) * h - 1.5 * max(0, ee) ^ 2, DN - 0.25, (a - 0.5) * 160 * h), 0.25 * u, 0.25 * u, 0.25 * u)
	end
end

function W:_wynik(t, C, tg) -- „GOAL!” albo „SAVED!”: spada na środek nieba, po chwili odlatuje w górę
	local t0 = Czas.NAPIS
	local jest = t > t0 - 0.2 and t < t0 + 1.95
	self.w.Parent = if jest then self.dom else nil
	if not jest then return end
	local asp = ekran()
	local sk = wbicie(t0, t)
	local od = gladko(t0 + 1.50, t0 + 1.90, t)
	local d = 1.02 -- bliżej niż plansza zwycięzcy i lecące klocki
	local h = min(0.34, asp * 0.84 / self.wszer) * sk * (1 + 0.03 * sin((t - t0) * 5))
	napis(self.wynik, C * CF((if GOL then -0.46 else -0.50) * asp * tg * d, (0.62 + 0.9 * od) * tg * d, -d) * CFrame.Angles(0, 0, rad(5 - 20 * max(0, sk - 1))), h * tg * d)
end
function W:_tap(C, tg, asp) -- słowa dogrywki
	local d = self.dog
	local st = d.stan
	d.f.Parent = if st then self.dom else nil
	if not st then return end
	local dl = 1.02
	local szer = min(1.26, 0.63 * asp) -- tyle miejsca zostaje między planszami na tej wysokości
	for faza, lista in d.slowa do
		for i, x in lista do
			if faza ~= st.faza then
				widac(x, false)
				continue
			end
			local wej = wyjscie(udzial(0, 0.16, st.t - 0.05 * (i - 1)), 3)
			local h = min(if faza == "tap" then 0.235 else 0.29, szer / x.caly)
			local skok, kat, duzo = 0, 0, 1
			if faza == "tap" then -- słowa podskakują po kolei, a każde stuknięcie podbija wszystkie
				local u = (st.t * 2.4 - 0.25 * (i - 1)) % 1
				skok = 0.055 * sin(pi * min(1, u / 0.55))
				kat = 3 * sin(st.t * 7 + i * 1.7)
				duzo = 1 + 0.07 * sin(pi * min(1, u / 0.55)) + 0.10 * exp(-10 * st.stuk)
			elseif faza == "moc" then
				duzo = 1 + 0.9 * exp(-9 * st.t) * max(0, 1 - st.t * 3) + 0.03 * sin(st.t * 12)
				kat = 4 - 10 * exp(-8 * st.t)
			else
				skok = -0.03 * gladko(0.1, 0.6, st.t)
				kat = -3
			end
			local yy = 0.80 - 0.36 * (x.w - 1) * h / 0.235 * (if faza == "tap" then 1 else 0.86) + skok
			local u = h * duzo * (0.3 + 0.7 * wej) * (if wej > 0 then 1 else 0) * (1 - (st.znika or 0))
			napis(x, C * CF((x.x * h + SKOS * yy) * tg * dl, yy * tg * dl, -dl - 0.004 * i) * CFrame.Angles(0, 0, rad(kat)), u * tg * dl)
		end
	end
end
return W
