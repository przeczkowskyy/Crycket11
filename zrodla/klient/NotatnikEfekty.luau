--!native
--!optimize 2
-- Wszystko, co przy notatniku jest z kostek: iskry, snopy, ramki, wyrwane kartki, godło zdobytego skilla, lampa i przygaszony świat. Czas, kotka i kamerę prowadzi Notatnik.luau.
-- Styl MIX: same kostki, a rzecz znika, bo maleje. Jedna pula KOSTEK powstaje raz na scenę i w każdym akcie robi co innego, więc naraz rusza się najwyżej ok. 80 części.
-- WARSTWY SZCZEBLI (s.szcz, gładko 0–6). Każdy szczebel dokłada nową rzecz do poprzednich:
--   1 szara ramka dookoła stron · 2 fala kostek przy każdym szczeblu i gęstsze iskry · 3 snopy z grzbietu i druga ramka · 4 druga ramka wiruje, kotek podskakuje
--   · 5 snopy jak słupy, świat gaśnie, kotek unosi się · 6 z notatnika wyrywają się kartki i krążą dookoła kotka
-- GODŁO: rysunek skilla z plansz starcia (Pojedynek/Wspolne/Godla) jako figura z kostek w obwódce barwy rzadkości. Składa się z kostek, które wyrzuciły strony, wisi chwilę
-- przed kamerą, a gdy spada baner, zeskakuje nad książkę i już tam zostaje; z niego wylatują znaki nazwy.
-- MYTHIC: za kotkiem układa się NOC z wielkich klocków (osobne 15 części, po ułożeniu stoją), a wielkie godło wschodzi na jej tle w wieńcu dziesięciu schodkowych promieni.
-- SECRET: po rozpadzie zwykłego wyniku każdy ma własny świat, własne „???” i własną oprawę godła. Od rozpadu do wybuchu gra funkcja ze SCENY, od wybuchu funkcja z FINALY (sen i final: gałęzie w _final), potem tło z _ruch;
--   barwy, ściana i miejsce godła: TAJNE, rzeźby z kostek: WZORY (budują się w tle, gdy gracz patrzy na zwykły wynik).
--   ABYSS BREAKER (otchlan): plac zalewa głębia, „?” płyną w trzech bąblach, w tle przepływa olbrzymi cień i z każdym znakiem nazwy zapala się na nim ćwierć gwiazdozbioru; po wybuchu wieloryb wyskakuje nad wodę,
--   a godło wstaje z morza między dwoma grzbietami fal. SILENT LOTUS (lotos): czarne lustro wody i prawie bezruch, zamiast „???” trzy krople z kręgami, potem z wody wynurza się pąk; po wybuchu otwiera się warstwa
--   po warstwie, a godło wychodzi z jego środka. GENESIS PAW (geneza): nie ma nic oprócz punktu, który bije jak serce; trzy orbity, potem światło, woda, ziemia i życie, a wielki wybuch układa się w łapę z galaktyk.
--   INFINITE DREAM (sen): kostki odpływają w górę, strony wyfruwają z książki i układają się w schody bez końca dookoła śpiącego księżyca-kota,
--   „Zzz”, a z każdym znakiem nazwy otwiera się jego złote oko; po wybuchu te same schody krążą dookoła godła. FINAL CHAPTER (final): świat traci kolory, za kotkiem zsuwa się biała kartka (PAPIER)
--   z kreskami jak w mandze, ołówek dopisuje znaki (Ksiega), a wybuch rozdziera kartkę na pół: wraca kolor, dookoła godła są kolorowe promienie i spada czerwona wstążka, która zostaje zakładką.
-- NOTATNIKI 7–11 mają własne światło kartek na oślep i drugą ramkę: zorza, neonowe światła, wieniec, szlam, mały smok (TEMATY).
-- WŁASNE SCENY z osobnych modułów (NotatnikOtwarcia: s.wl, NotatnikNajlepsze: s.naj) rysują tą samą pulą przez _plytka i _kostka, a do tego mają własne kostki (E:dodaj → ef.otwP, ef.najP) i wzory (E:_wezWzory).
-- UCZCIWOŚĆ: w pierwszym akcie nic nie bierze mocy z wyniku, tylko ze szczebla, na którym bęben stoi TERAZ.
local RS = game:GetService("ReplicatedStorage")
local Wspolne, Crycket = RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne"), RS:WaitForChild("Crycket")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local Godla = require(Wspolne:WaitForChild("Godla"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Lighting = game:GetService("Lighting")
local gladko, mix, los, wyjscie = L.gladko, L.mix, L.los, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, abs, clamp, floor = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.abs, math.clamp, math.floor
local TAU, Y = 2 * pi, Vector3.yAxis
local E = {}
E.__index = E

---------------------------------------------------------------- miejsca w układzie kotka (−Z przed nim, stopy w zerze)
local PION = rad(54) -- jak bardzo strony patrzą w górę
local NORM, WGORE = V3(0, sin(PION), cos(PION)), V3(0, cos(PION), -sin(PION)) -- normalna stron i kierunek „w górę strony”
local KSIAZKA = V3(0, 4.20, -3.66)
E.NORM, E.WGORE, E.KSIAZKA = NORM, WGORE, KSIAZKA
local DALEKO = CF(0, 4000, 0) -- tu czekają niewidoczne kostki
-- pula: pary iskier (kostka i mniejsza za nią), snopy, dwie ramki po 16 i jedna kostka ciszy
local PAR, SNOPOW, W_SNOPIE, W_RAMCE = 14, 5, 4, 16
local OD_SNOPOW = 2 * PAR
local OD_RAMKI = OD_SNOPOW + SNOPOW * W_SNOPIE
local OD_RAMKI2 = OD_RAMKI + W_RAMCE
local PUNKT = OD_RAMKI2 + W_RAMCE + 1
E.KOSTEK = PUNKT
-- NOC (tylko MYTHIC): ściana z wielkich ciemnych klocków, która układa się za godłem. Zasłania niebo i lobby, więc godło świeci tak samo o każdej porze i w każdym miejscu. Ułożona już się nie rusza.
local NOC_X, NOC_Y, NOC_SZER, NOC_WYS, NOC_Z = 5, 3, 15, 12, -24
local NOC_BOK, NOC_GORA = 34, 16 -- o tyle dłuższe są skrajne kolumny (na zewnątrz) i wyższy górny rząd: kamera skręca i na szerokim ekranie widać było plac za końcem ściany
local NOC_K = { RGB(24, 13, 56), RGB(33, 18, 72) }
local ZIEM_X, ZIEM_Z = 5, 3 -- SECRET: tyle klocków przykrywa plac, żeby jasny bruk nie świecił w mroku
local PAPIERU, PAPIER_WYS, PAPIER_Z = 8, 4.4, -15.4 -- FINAL CHAPTER: tyle pasów ma kartka za kotkiem (każdy z dwóch połówek), wysokość pasa i jak daleko stoi (bliżej niż NOC)
local BIEL_KARTKI, SZARY, TUSZ, TUSZ2 = RGB(252, 251, 248), RGB(196, 194, 198), RGB(16, 14, 20), RGB(58, 54, 66)
local KARTEK = 12 -- wyrwane kartki (MYTHIC) zajmują pierwsze kostki iskier

---------------------------------------------------------------- barwy: przy szybkich kartkach zmienia się odcień, a jasność zostaje ta sama, więc nic nie miga
local BIEL, BLYSK, KREM = Color3.new(1, 1, 1), RGB(255, 244, 214), RGB(255, 238, 208)
local NOC, MROK = RGB(204, 194, 242), RGB(52, 34, 96) -- odcień przygaszonego świata i zgaszonych stron
local function jasnosc(c)
	local function l(x) return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4 end
	return 0.2126 * l(c.R) + 0.7152 * l(c.G) + 0.0722 * l(c.B)
end
local function blada(k) -- rozjaśniona do wspólnej jasności
	local a, b = 0, 1
	for _ = 1, 12 do
		local x = (a + b) / 2
		if jasnosc(k:Lerp(BIEL, x)) < 0.61 then a = x else b = x end
	end
	return k:Lerp(BIEL, b)
end
local BARWY, BLADE = {}, {}
for _, r in Katalog.RZADKOSCI do BARWY[r.nr], BLADE[r.nr] = r.kolor, blada(r.kolor) end -- według miejsca na drabinie (1–14), nie według szczebla sceny
local NEUTRALNE = { blada(RGB(255, 214, 150)), blada(RGB(176, 184, 255)) } -- kartki na oślep: ciepła i chłodna, żadna nie jest barwą rzadkości
E.BARWY = BARWY
E.TAJNE = RGB(255, 206, 96) -- światło SECRET: ciepłe złoto
local TAJNE = { -- ob: obwódka godła; noc: barwy klocków za nim po wybuchu; ruch: rodzaj i barwy kostek; swiatlo: barwa lampy i stron; mrok: jak bardzo przygasa kotek po rozpadzie;
	-- odcien: barwa całego obrazu, gdy światło wraca; rzedy: barwy ściany od dołu; zalewa: ściana podnosi się jak woda; godlo: zamiast wiersza z GODLO
	otchlan = { ob = RGB(255, 196, 70), noc = { RGB(5, 10, 46), RGB(8, 16, 60) }, rzedy = { { RGB(8, 18, 72), RGB(10, 23, 84) }, { RGB(11, 36, 116), RGB(14, 43, 130) }, { RGB(18, 72, 168), RGB(22, 84, 186) } }, zalewa = true, ruch = "banki",
		b = { RGB(58, 98, 236), RGB(110, 180, 255), RGB(38, 66, 190), RGB(255, 214, 120) }, swiatlo = RGB(120, 196, 255), mrok = 0.25, odcien = RGB(222, 236, 255),
		godlo = { V3(0.10, 11.6, -11.0), 8.8, V3(0, 7.30, -4.40), 2.15, 1, 3, V3(0.10, 1.0, -11.0) } },
	lotos = { ob = RGB(214, 138, 40), noc = { RGB(6, 6, 9), RGB(9, 9, 13) }, ruch = "platki", b = { RGB(244, 240, 234), RGB(214, 208, 204), RGB(250, 248, 244), RGB(226, 218, 214) }, jeden = RGB(214, 26, 44), swiatlo = RGB(236, 232, 240), mrok = 0.45, odcien = RGB(255, 248, 242),
		godlo = { V3(0.10, 10.7, -11.0), 7.2, V3(0, 7.10, -4.40), 2.05, 0, 1, V3(0.10, 6.4, -11.2) } },
	geneza = { ob = RGB(255, 240, 200), noc = { RGB(5, 3, 13), RGB(8, 5, 20) }, ruch = "galaktyka", b = { RGB(255, 206, 90), RGB(150, 84, 240), RGB(255, 236, 176), RGB(86, 120, 240) }, swiatlo = RGB(255, 220, 140), mrok = 0.8, odcien = RGB(255, 240, 224),
		godlo = { V3(0.10, 10.2, -11.0), 4.9, V3(0, 7.15, -4.40), 1.75, 1, 3, V3(0.10, 10.2, -11.0) } },
	sen = { ob = RGB(74, 62, 176), noc = { RGB(34, 27, 108), RGB(50, 39, 142) }, ruch = "sen", b = { RGB(150, 130, 246), RGB(255, 214, 110), RGB(226, 208, 255), RGB(74, 84, 216) }, swiatlo = RGB(196, 176, 255), mrok = 0.22 },
	final = { ob = RGB(224, 36, 48), noc = { RGB(26, 16, 74), RGB(42, 24, 104) }, ruch = "kartki", b = { RGB(250, 248, 242), RGB(224, 220, 214) }, swiatlo = RGB(240, 238, 232),
		wybuch = { RGB(255, 60, 60), RGB(255, 150, 36), RGB(255, 224, 60), RGB(60, 206, 255), RGB(190, 90, 255), RGB(255, 252, 244) } },
}
-- notatniki, które mają własny charakter, zanim bęben zacznie się wspinać: światło kartek (dwie barwy na oślep, żadna nie jest barwą rzadkości), barwy kostek i co robi druga ramka
local TEMATY = {
	notes7 = { swiatlo = { blada(RGB(170, 240, 250)), blada(RGB(190, 186, 255)) }, b = { RGB(120, 246, 214), RGB(110, 214, 255), RGB(170, 150, 255), RGB(236, 250, 255) }, ramka = "zorza" },
	notes8 = { swiatlo = { blada(RGB(255, 150, 226)), blada(RGB(120, 236, 255)) }, b = { RGB(255, 70, 190), RGB(50, 232, 255), RGB(168, 104, 248), RGB(255, 190, 240) }, ramka = "neon" },
	notes10 = { swiatlo = { blada(RGB(196, 255, 110)), blada(RGB(186, 146, 255)) }, b = { RGB(112, 232, 64), RGB(150, 78, 232), RGB(212, 255, 120), RGB(104, 60, 186) }, ramka = "szlam" },
	notes11 = { swiatlo = { blada(RGB(255, 186, 196)), blada(RGB(150, 240, 206)) }, b = { RGB(222, 40, 62), RGB(38, 188, 140), RGB(255, 200, 72), RGB(255, 178, 208) }, ramka = "smok" },
	notes9 = { swiatlo = { blada(RGB(255, 236, 190)), blada(RGB(186, 216, 255)) }, b = { RGB(255, 206, 96), RGB(255, 250, 238), RGB(236, 170, 50), RGB(120, 190, 255) }, ramka = "wieniec" },
}

function E.swiatloTajne(skill) return TAJNE[skill] and TAJNE[skill].swiatlo or E.TAJNE end

---------------------------------------------------------------- drabina finału (klasa 1–6)
-- isk: par iskier po wybuchu; orb: kostek krąży dookoła godła; snop: jak mocne zostają snopy; ziemia: ile fal idzie po ziemi przy pełnej liczbie; font: tryska fontanna; noc: ile zostaje mroku
local MOC = {
	{ isk = 2, orb = 0, snop = 0, ziemia = 0, noc = 0 },
	{ isk = 4, orb = 0, snop = 0, ziemia = 1, noc = 0.06 },
	{ isk = 6, orb = 8, snop = 0.18, ziemia = 1, noc = 0.22 },
	{ isk = 9, orb = 12, snop = 0.34, ziemia = 1, noc = 0.34 },
	{ isk = 14, orb = 16, snop = 0.55, ziemia = 2, noc = 0.42, font = true },
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 3, noc = 0.60 }, -- świat ciemnieje mniej, bo za godłem stoi NOC z klocków, a złoto ma świecić
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 3, noc = 0.55 },
	{ isk = 14, orb = 16, snop = 1.00, ziemia = 4, noc = 0.55 },
}
local ODSTEP = { 0.42, 0.42, 0.42, 0.42, 0.42, 0.85, 0.85, 0.85 } -- między falami po ziemi
function E.fale(nr) -- → ile sekund po pełnej liczbie rusza każda fala kostek po ziemi
	local w = {}
	for i = 1, MOC[nr].ziemia do w[i] = (i - 1) * ODSTEP[nr] end
	return w
end
-- godło: { miejsce i bok przed kamerą, miejsce i bok nad książką, obrotów na początku, obrotów przy pełnej liczbie, skąd wychodzi (bez tego z książki) }
local GODLO = {
	{ V3(0.25, 7.9, -2.7), 2.7, V3(0, 6.28, -4.15), 2.10, 1, 0 },
	{ V3(0.25, 8.0, -2.6), 2.9, V3(0, 6.28, -4.15), 2.20, 1, 1 },
	{ V3(0.27, 8.2, -2.4), 3.2, V3(0, 6.30, -4.20), 2.25, 1, 1 },
	{ V3(0.30, 8.4, -2.1), 3.5, V3(0, 6.32, -4.25), 2.30, 1, 1 },
	{ V3(0.32, 8.6, -1.9), 3.8, V3(0, 6.34, -4.30), 2.35, 1, 2 },
	{ V3(0.10, 13.3, -11.0), 12.6, V3(0, 7.30, -4.40), 2.30, 1, 2 },
	{ V3(0.10, 13.4, -11.0), 13.2, V3(0, 7.30, -4.40), 2.40, 1, 2 },
	{ V3(0.10, 13.2, -11.0), 11.4, V3(0, 7.35, -4.40), 2.30, 1, 3 },
}

local function wierszGodla(nr, skill) return if nr == 8 and TAJNE[skill] and TAJNE[skill].godlo then TAJNE[skill].godlo else GODLO[max(1, nr)] end

---------------------------------------------------------------- pula
local function niewidoczna(nazwa)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = nazwa, true, false, false, false, 1, V3(1, 1, 1)
	return p
end
function E.nowe()
	local s = setmetatable({ kostki = {}, cfy = {}, roz = {}, kol = {} }, E)
	local dom = niewidoczna("Notatnik")
	dom.CFrame = CFrame.identity
	s.dom = dom
	for i = 1, PUNKT do
		local k = niewidoczna("Kostka")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.Neon, BLYSK
		k.CFrame, k.Parent = DALEKO, dom
		s.kostki[i], s.cfy[i], s.roz[i], s.kol[i] = k, DALEKO, V3(1, 1, 1), BLYSK
	end
	s.noc, s.nocCf = {}, {}
	for i = 1, NOC_X * NOC_Y do
		local k = niewidoczna("Noc")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.SmoothPlastic, NOC_K[i % 2 + 1]
		k.CFrame, k.Parent = DALEKO, dom
		s.noc[i], s.nocCf[i] = k, DALEKO
	end
	-- lampa barwi łapki i pyszczek, a świat dookoła przygasa
	s.latarnia, s.lampa = niewidoczna("Latarnia"), Instance.new("PointLight")
	s.lampa.Range, s.lampa.Brightness, s.lampa.Shadows, s.lampa.Parent = 14, 0, false, s.latarnia
	s.latarnia.Parent = dom
	s.cc = Instance.new("ColorCorrectionEffect")
	s.cc.Name, s.cc.Enabled, s.cc.Parent = "SwiatloNotatnika", false, Lighting
	dom.Parent = workspace
	return s
end
function E:_plytka(i, cf, roz, kol) -- od razu ma dobry rozmiar; zbyt mała się nie pokazuje. Pisze tylko przy zmianie.
	if roz.X < 0.03 then return end
	self.cfy[i] = cf
	local r = self.roz[i]
	if abs(roz.X - r.X) > 0.006 or abs(roz.Y - r.Y) > 0.006 or abs(roz.Z - r.Z) > 0.006 then
		self.roz[i] = roz
		self.kostki[i].Size = roz
	end
	if self.kol[i] ~= kol then
		self.kol[i] = kol
		self.kostki[i].Color = kol
	end
end
function E:_kostka(i, cf, bok, kol) self:_plytka(i, cf, V3(bok, bok, bok), kol) end
function E:_oddaj() -- wszystkie naraz; te bez miejsca w tej klatce czekają daleko
	for i = 1, #self.kostki do self.cfy[i] = self.cfy[i] or DALEKO end
	workspace:BulkMoveTo(self.kostki, self.cfy, Enum.BulkMoveMode.FireCFrameChanged)
end

function E:dodaj(ile) -- kostki modułu z własną sceną; ile = { neon = świecące, plastik = gładkie } → P: _plytka(P.n + i, …) to i-ta świecąca, _plytka(P.p + i, …) i-ta gładka
	local neon, plastik = ile and ile.neon or 0, ile and ile.plastik or 0
	local P = { n = #self.kostki, p = #self.kostki + neon }
	for i = 1, neon + plastik do
		local nr = P.n + i
		local k = niewidoczna("Kostka")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, if i <= neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, BLYSK
		k.CFrame, k.Parent = DALEKO, self.dom
		self.kostki[nr], self.roz[nr], self.kol[nr] = k, V3(1, 1, 1), BLYSK
	end
	return P
end

---------------------------------------------------------------- godło: 16 × 16 pikseli i obwódka w barwie rzadkości, więc siatka ma 18 × 18 kostek i bok 1
local gotowe = {} -- [skill] = wzór; powstaje raz, potem są tylko kopie
local function zbudujGodlo(skill) -- oddaje klatki
	local k = Katalog.wg.SKILLE[skill]
	local g = k and Godla[k.nazwa]
	if not g then return nil end
	local barwy = {}
	local suma, ile = 0, 0 -- średnia jasność rysunku
	for z, hex in g.b do
		local c = Color3.fromHex(hex)
		for _, w in g.r do
			local _, n = string.gsub(w, z, "")
			suma, ile = suma + n * jasnosc(c), ile + n
		end
		barwy[z] = { L.E(c), L.E(c:Lerp(Color3.new(), 0.09)), 0.050 + 0.035 * jasnosc(c) } -- jaśniejsze piksele wystają dalej
	end
	local rz = Katalog.RZADKOSCI[k.rzadkosc]
	local ob = if rz.id == "secret" then (TAJNE[skill] or TAJNE.geneza).ob elseif rz.id == "legendary" and suma / max(1, ile) > 0.16 then Color3.fromHex(g.tlo) else rz.kolor:Lerp(BIEL, 0.15) -- na złotym feniksie złota obwódka by zniknęła, za to czarnemu smokowi jest potrzebna
	local OB = { L.E(ob), L.E(ob:Lerp(Color3.new(), 0.12)) }
	local CIEN = Color3.fromHex(g.tlo)
	local function znak(x, y)
		local z = if x >= 1 and x <= 16 and y >= 1 and y <= 16 then string.sub(g.r[y], x, x) else "."
		return if z == "." then nil else z
	end
	return L.plaskorzezba(18, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 18), 17 - floor((py + 0.5) * 18)
		local z, co = znak(x, y), (x + y) % 2 + 1 -- sąsiednie kostki mają dwa bliskie tony, więc widać, że to klocki
		if z then return barwy[z][co], barwy[z][3] end
		local obok = 0
		for a = -1, 1 do for b = -1, 1 do if znak(x + a, y + b) then obok += 1 end end end
		if obok >= 5 then return CIEN, 0.030 end -- szpara wewnątrz rysunku jest ciemna, inaczej głowa feniksa zlewa się ze skrzydłami
		return if obok > 0 then OB[co] else nil, 0.036
	end)
end
-- FINAL CHAPTER: „?” z pikseli, biały w obwódce z tuszu; trzy kopie wypadają z książki
local PYT = {
	"...######...",
	"..########..",
	".####..####.",
	".###....###.",
	".###....###.",
	".......####.",
	"......####..",
	".....####...",
	"....####....",
	"....###.....",
	"............",
	"....###.....",
	"....###.....",
	"....###.....",
}
local ZET = { -- INFINITE DREAM: zamiast „?” chrapie księżyc
	"............",
	".##########.",
	".##########.",
	".##########.",
	"........###.",
	".......###..",
	"......###...",
	".....###....",
	"....###.....",
	"...###......",
	".##########.",
	".##########.",
	".##########.",
	"............",
}
local function zbudujPyt(skill)
	local W = if skill == "sen" then ZET else PYT
	local function pelne(x, y) return y >= 1 and y <= #W and x >= 1 and x <= 12 and string.sub(W[y], x, x) == "#" end
	local Z1, Z2, Z3, OB
	if skill == "sen" then Z1, Z2, Z3, OB = L.E(RGB(246, 238, 255)), L.E(RGB(230, 216, 255)), L.E(RGB(188, 166, 248)), L.E(RGB(30, 20, 84))
	else Z1, Z2, Z3, OB = L.E(RGB(255, 255, 255)), L.E(RGB(236, 234, 230)), L.E(RGB(150, 146, 152)), L.E(TUSZ) end
	return L.plaskorzezba(16, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 16) - 1, 15 - floor((py + 0.5) * 16)
		if pelne(x, y) then
			return if not pelne(x, y - 1) or not pelne(x - 1, y) then Z1 elseif not pelne(x, y + 1) or not pelne(x + 1, y) then Z3 else Z2, 0.10
		end
		for a = -1, 1 do for b = -1, 1 do if pelne(x + a, y + b) then return OB, 0.05 end end end
		return nil, 0
	end)
end
---------------------------------------------------------------- płaskorzeźby sekretów: każda powstaje raz (gotowe), potem są tylko kopie
local function linia(T, t) -- wartość łamanej { { t, v }, … }
	for i = 2, #T do
		if t <= T[i][1] then return mix(T[i - 1][2], T[i][2], (t - T[i - 1][1]) / (T[i][1] - T[i - 1][1])) end
	end
	return T[#T][2]
end
local function odcinek(x, y, a, b, w0, w1) -- czy punkt leży na klinie od a (połowa grubości w0) do b (w1)
	local dx, dy = b[1] - a[1], b[2] - a[2]
	local u = clamp(((x - a[1]) * dx + (y - a[2]) * dy) / (dx * dx + dy * dy), 0, 1)
	local px, py = x - a[1] - u * dx, y - a[2] - u * dy
	return px * px + py * py <= mix(w0, w1, u) ^ 2
end
-- ABYSS BREAKER: wieloryb z kocimi uszami, bokiem, głową w prawo; 40 × 24 piksele
local W_GRZBIET = { { 0, 5.0 }, { 0.12, 3.9 }, { 0.30, 4.8 }, { 0.50, 6.6 }, { 0.70, 7.4 }, { 0.86, 6.4 }, { 0.95, 4.4 }, { 1, 1.4 } }
local W_BRZUCH = { { 0, 2.6 }, { 0.12, 1.2 }, { 0.30, -1.2 }, { 0.50, -4.4 }, { 0.70, -6.0 }, { 0.86, -5.4 }, { 0.95, -3.4 }, { 1, -0.6 } }
local function wieloryb(x, y) -- → część ciała w pikselu (x 0–39, y od −12) albo nil
	local t = (x - 6.5) / 32.5
	if t >= 0 and t <= 1 then
		local gora, dol = linia(W_GRZBIET, t), linia(W_BRZUCH, t)
		if y <= gora and y >= dol then
			local h = (y - dol) / (gora - dol)
			if x > 15 and h < 0.44 then return "brzuch", h end
			return "grzbiet", h
		end
	end
	if odcinek(x, y, { 23, -3 }, { 15.5, -9.5 }, 2.3, 0.7) then return "pletwa", 0.4 end
	if odcinek(x, y, { 7.5, 3.9 }, { 0.6, 9.4 }, 1.7, 0.8) or odcinek(x, y, { 7.5, 3.6 }, { 1.2, -1.6 }, 1.7, 0.8) then return "ogon", 0.5 end
	for _, u in { 28.5, 33 } do
		local pod = linia(W_GRZBIET, (u - 6.5) / 32.5) - 0.6
		if y > pod and abs(x - u) <= 2.1 * (1 - (y - pod) / 4.4) then return "ucho", (y - pod) / 4.4 end
	end
	return nil
end
local OKO = { ".cccc.", "cbzccc", "czzccc", "czzzzc", ".cccc." }
local function zbudujWieloryba(cien)
	local function k(r, g, b) return L.E(RGB(r, g, b)) end
	local G1, G2, G3, G4 = k(150, 206, 255), k(84, 146, 255), k(50, 92, 232), k(38, 62, 188)
	local B1, B2, OCZ, ZR, RYSA, ROZ, GW = k(246, 246, 255), k(196, 206, 246), k(255, 196, 60), k(16, 12, 48), k(30, 44, 140), k(255, 150, 190), k(255, 232, 160)
	local C1, C2, C3 = RGB(3, 7, 32), RGB(44, 104, 226), RGB(20, 50, 134)
	return L.plaskorzezba(40, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 40), floor(py * 40)
		local co, h = wieloryb(x, y)
		if not co then return nil end
		if cien then
			for i = 0, 7 do -- obrys: jaśniejszy od góry, skąd pada światło
				local a, b = floor(1.5 * cos(i * pi / 4) + 0.5), floor(1.5 * sin(i * pi / 4) + 0.5)
				if not wieloryb(x + a, y + b) then return if b > 0 or a > 0 and co == "grzbiet" then C2 else C3, 0.02 end
			end
			return C1, 0.02
		end
		local oko = if x > 29 and OKO[4 - y] then string.sub(OKO[4 - y], x - 29, x - 29) else "" -- kocie oko: złota tęczówka, duża źrenica, biały błysk
		if oko ~= "" and oko ~= "." then return if oko == "c" then ZR elseif oko == "b" then B1 else OCZ, 0.045 end
		if co == "brzuch" then
			if h > 0.36 then return RYSA, 0.028 end
			return if (y + 40) % 2 == 0 then B1 else B2, 0.035
		elseif co == "ucho" then return if h > 0.2 and h < 0.7 and (x == 28 or x == 33) then ROZ else G2, 0.03
		elseif co == "ogon" then return if (x + y) % 2 == 0 then G2 else G1, 0.03
		elseif co == "pletwa" then return if (x + y) % 2 == 0 then G4 else G3, 0.055 end
		if los(x * 41 + y, 71) > 0.94 then return GW, 0.04 end
		return if h > 0.88 then G1 elseif h > 0.68 then G2 elseif (x + y) % 2 == 0 then G3 else G4, 0.03
	end, { ny = 24 })
end
local MALY_PYT = { ".#####.", "##...##", "##...##", "....##.", "...##..", "...##..", ".......", "...##..", "...##.." }
local function zbudujBabel() -- „?” zamknięty w bąblu
	local O1, O2, BL, ZN, CI = L.E(RGB(150, 220, 255)), L.E(RGB(84, 160, 250)), L.E(RGB(240, 252, 255)), L.E(RGB(255, 222, 124)), RGB(12, 30, 96)
	local function pelne(x, y) return y >= 1 and y <= 9 and x >= 1 and x <= 7 and string.sub(MALY_PYT[y], x, x) == "#" end
	return L.plaskorzezba(19, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 19), floor((py + 0.5) * 19)
		local r = math.sqrt((x - 9) ^ 2 + (y - 9) ^ 2)
		if r <= 9.4 and r > 8.2 then return if x + y > 24 then O2 else O1, 0.05 end
		if r > 6.0 and r <= 7.3 and x < 7 and y > 11 then return BL, 0.05 end -- odblask
		local a, b = x - 5, 14 - y
		if pelne(a, b) then return ZN, 0.09 end
		for i = -1, 1 do for j = -1, 1 do if pelne(a + i, b + j) then return CI, 0.05 end end end
		return nil
	end)
end
local function zbudujFale(lustro) -- grzebień z banera zawija się nad godło; pasy prądu biegną po łuku
	local function k(r, g, b) return L.E(RGB(r, g, b)) end
	local PIA, J, S, C, G, GW = k(244, 251, 255), k(150, 214, 255), k(78, 146, 255), k(42, 84, 230), k(30, 46, 160), k(255, 220, 130)
	return L.plaskorzezba(30, 0.5, function(px, py)
		if lustro then px = -px end
		local hx, hy = px - 0.15, py - 0.09
		local r = math.sqrt(hx * hx + hy * hy)
		local a = math.deg(math.atan2(hy, hx)) -- 0 w prawo, 90 w górę
		local rz = math.sqrt((px - 0.02) ^ 2 + (py - 0.03) ^ 2)
		local dno = -0.30 + 0.035 * sin(17 * px)
		local x, y = floor((px + 0.5) * 30), floor((py + 0.5) * 30)
		-- krople piany pod czubkiem grzebienia
		for _, p in { { 0.40, 0.04, 0.045 }, { 0.33, -0.02, 0.035 }, { 0.44, -0.06, 0.028 }, { 0.26, 0.05, 0.03 } } do
			if (px - p[1]) ^ 2 + (py - p[2]) ^ 2 < p[3] ^ 2 then return PIA, 0.07 end
		end
		if py < dno then
			if py > dno - 0.05 then return PIA, 0.06 end
			return if (y + floor(1.4 * sin(0.7 * x))) % 4 == 0 then S elseif y < 3 then G else C, 0.04
		end
		if r < 0.20 or a > -78 and a < 12 then return nil end
		if rz > 0.455 and py > -0.05 or px < -0.44 then return nil end
		if rz > 0.40 and py > 0.0 or a < 34 and a > 0 then return PIA, 0.07 end -- piana na grzbiecie i na czubku
		if los(x * 31 + y, 74) > 0.965 then return GW, 0.06 end
		local t = (r - 0.20) / 0.052
		local pas = floor(t + 0.5 * sin(0.05 * a))
		return if pas <= 0 then J elseif pas % 3 == 0 then S elseif pas % 3 == 1 then C else G, 0.05
	end)
end
-- SILENT LOTUS
local function zbudujKrople()
	local J, S, C = L.E(RGB(255, 255, 255)), L.E(RGB(232, 230, 242)), L.E(RGB(176, 174, 198))
	return L.plaskorzezba(14, 0.5, function(px, py)
		local w = if py < -0.12 then math.sqrt(max(0, 0.30 ^ 2 - (py + 0.18) ^ 2)) else 0.30 * (1 - (py + 0.12) / 0.60) ^ 1.25
		if py > 0.47 or abs(px) > w then return nil end
		return if px < -0.03 and py < 0.02 and py > -0.30 then J elseif px > 0.5 * w then C else S, 0.05
	end)
end
local function zbudujPlatek(ton) -- 1 z przodu, 2 w środku, 3 z tyłu, 4 odbicie w wodzie. Płatek od płatka oddziela jasny brzeg (ciemne obwódki robiły z kwiatu szyszkę), a ze środka kwiatu pada na nie złote światło, jak na banerze
	local T = ({ { 240, 222, 220, 255, 253, 248 }, { 196, 180, 208, 255, 250, 252 }, { 122, 110, 150, 232, 222, 242 }, { 18, 16, 28, 56, 52, 70 } })[ton]
	local Z = ({ { 255, 236, 196 }, { 255, 222, 140 }, { 255, 208, 134 }, { 60, 48, 40 } })[ton]
	local C = if ton == 4 then { 14, 12, 26 } else { 132, 120, 160 } -- barwa cienia
	local function k(x, cien, zl)
		local c = {}
		for i = 1, 3 do c[i] = mix(mix(mix(T[i], T[i + 3], x), Z[i], zl), C[i], cien) // 1 end
		local b = RGB(c[1], c[2], c[3])
		return if ton == 4 then b else L.E(b)
	end
	return L.plaskorzezba(22, 0.5, function(px, py)
		local y = py + 0.5
		local w = if y > 0.46 then 0.26 * ((1.03 - y) / 0.57) ^ 0.80 else 0.26 * (0.42 + 0.58 * sin(pi * y / 0.92))
		if abs(px) > w then return nil end
		local x = floor(min(1, 1.05 * y) * 6) / 6
		local zl = floor(5 * max(0, 1 - y / (if ton == 1 then 0.35 else 0.74)) + 0.5) / 5 * 0.9
		if abs(px) > w - 0.047 or y > 0.93 then return k(min(1, x + 0.4), if px > 0 then 0.22 else 0, 0.6 * zl), 0.03 end
		return k(x, if px > 0.02 then 0.34 else 0.10, zl), 0.02
	end)
end
-- GENESIS PAW: globy (1 światło, 2 woda, 3 ziemia, 4 życie; ląd ma kształt łapy) i planety z orbit
local function lad(x, y)
	if (x / 0.215) ^ 2 + ((y + 0.17) / 0.17) ^ 2 < 1 then return true end
	for _, p in { { -0.28, 0.05 }, { -0.105, 0.20 }, { 0.105, 0.20 }, { 0.28, 0.05 } } do if ((x - p[1]) / 0.082) ^ 2 + ((y - p[2]) / 0.105) ^ 2 < 1 then return true end end
	return false
end
local GLOB_K = {
	{ RGB(255, 252, 226), RGB(255, 226, 128), RGB(246, 176, 56) },
	{ RGB(150, 224, 255), RGB(66, 146, 250), RGB(38, 88, 210) },
	{ RGB(238, 184, 112), RGB(204, 134, 72), RGB(150, 88, 60) },
	{ RGB(160, 240, 120), RGB(84, 204, 92), RGB(44, 148, 86) },
}
local function zbudujGlob(etap)
	return L.plaskorzezba(26, 0.5, function(px, py)
		local r = math.sqrt(px * px + py * py)
		if r > 0.49 then return nil end
		local sw = -0.75 * px + 0.75 * py + 0.5 * math.sqrt(max(0, 0.25 - r * r)) - 0.10 -- światło z lewej góry
		local ton = if sw > 0.24 then 1 elseif sw > -0.12 then 2 else 3
		local x, y = floor((px + 0.5) * 26), floor((py + 0.5) * 26)
		local W, h = GLOB_K[if etap == 1 then 1 else 2], 0.05
		if etap >= 3 and lad(px, py) then W, h = GLOB_K[etap], 0.085
		elseif etap == 1 and los(x * 27 + y, 72) > 0.86 then ton = 1
		elseif etap == 2 and (y + floor(1.5 * sin(x * 0.9))) % 6 == 0 and ton < 3 then return L.E(RGB(232, 248, 255)), 0.07
		elseif etap == 4 and (y == 21 and x > 8 and x < 16 or y == 20 and x > 6 and x < 13 or y == 4 and x > 13 and x < 20) then return L.E(RGB(248, 250, 255)), 0.10 end -- chmury
		if etap == 4 and lad(px, py) and los(x * 27 + y, 73) > 0.90 then return L.E(RGB(255, 170, 206)), 0.10 end -- kwiaty
		return L.E(W[ton]), h + 0.02 * (1 - 2 * r)
	end)
end
local function zbudujPlanete(a, b, c)
	return L.plaskorzezba(12, 0.5, function(px, py)
		if px * px + py * py > 0.235 then return nil end
		local sw = py - px
		return L.E(if sw > 0.28 then a elseif sw > -0.26 then b else c), 0.06
	end)
end
local function wirBarwa(x, y, sk) -- galaktyka w opuszce: jasny środek i dwa ramiona
	local r = math.sqrt(x * x + y * y)
	if r < 0.075 then return RGB(255, 246, 214) end
	local f = cos(2 * math.atan2(y, x) + 15 * r + sk)
	if f > 0.45 then return if r < 0.20 then RGB(255, 178, 214) else RGB(190, 112, 255) end
	return if f > -0.25 then RGB(112, 62, 214) else RGB(56, 28, 122)
end
local function zbudujPaluch()
	local Z1, Z2 = L.E(RGB(255, 232, 150)), L.E(RGB(250, 180, 50))
	return L.plaskorzezba(22, 0.5, function(px, py)
		local r = math.sqrt(px * px + py * py)
		if r > 0.49 then return nil end
		if r > 0.43 then return Z1, 0.06 elseif r > 0.36 then return Z2, 0.08 end
		return L.E(wirBarwa(px, py, 0)), 0.04
	end)
end
local function wPoduszce(x, y) -- duża opuszka: zaokrąglony trójkąt z trzema płatami u dołu
	return (x / 0.31) ^ 2 + ((y - 0.11) / 0.28) ^ 2 < 1 or ((abs(x) - 0.25) / 0.225) ^ 2 + ((y + 0.13) / 0.225) ^ 2 < 1 or (x / 0.41) ^ 2 + ((y + 0.03) / 0.27) ^ 2 < 1
end
local function zbudujPoduszke()
	local Z1, Z2 = L.E(RGB(255, 232, 150)), L.E(RGB(250, 180, 50))
	local function brzeg(x, y, d) for i = 0, 7 do if not wPoduszce(x + d * cos(i * pi / 4), y + d * sin(i * pi / 4)) then return true end end return false end
	return L.plaskorzezba(36, 0.5, function(px, py)
		if not wPoduszce(px, py) then return nil end
		if brzeg(px, py, 0.030) then return Z1, 0.04 elseif brzeg(px, py, 0.062) then return Z2, 0.05 end
		return L.E(wirBarwa(0.85 * px, 0.85 * (py + 0.02), 1)), 0.02
	end)
end
-- [skill] = { { pole w E, { { klucz, budowa }, … }, ile kopii } }; ile = 0: jedna rzecz zamiast listy, a przy wielu kluczach powstaje po jednej z każdego
local WZORY = { -- nazwa staje się polem self.<nazwa>, więc nie może być taka sama jak nazwa funkcji E
	otchlan = { { "pyt", { { "babel", zbudujBabel } }, 3 }, { "cien", { { "cien", function() return zbudujWieloryba(true) end } }, 0 }, { "wiel", { { "wieloryb", function() return zbudujWieloryba(false) end } }, 0 },
		{ "grzbiety", { { "fala1", function() return zbudujFale(false) end }, { "fala2", function() return zbudujFale(true) end } }, 1 } },
	lotos = { { "pyt", { { "kropla", zbudujKrople } }, 3 }, { "platki3", { { "platek3", function() return zbudujPlatek(3) end } }, 7 }, { "platki2", { { "platek2", function() return zbudujPlatek(2) end } }, 4 },
		{ "platki1", { { "platek1", function() return zbudujPlatek(1) end } }, 3 }, { "platki4", { { "platek4", function() return zbudujPlatek(4) end } }, 7 } },
	geneza = {
		{ "pyt", { { "planeta1", function() return zbudujPlanete(RGB(255, 246, 200), RGB(255, 204, 84), RGB(224, 140, 40)) end }, { "planeta2", function() return zbudujPlanete(RGB(226, 190, 255), RGB(160, 92, 250), RGB(98, 52, 190)) end },
			{ "planeta3", function() return zbudujPlanete(RGB(180, 224, 255), RGB(92, 140, 250), RGB(50, 78, 200)) end } }, 1 },
		{ "globy", { { "glob1", function() return zbudujGlob(1) end }, { "glob2", function() return zbudujGlob(2) end }, { "glob3", function() return zbudujGlob(3) end }, { "glob4", function() return zbudujGlob(4) end } }, 1 },
		{ "poduszka", { { "poduszka", zbudujPoduszke } }, 0 }, { "palce", { { "paluch", zbudujPaluch } }, 4 },
	},
	sen = { { "pyt", { { "?sen", function() return zbudujPyt("sen") end } }, 3 } },
	final = { { "pyt", { { "?final", function() return zbudujPyt("final") end } }, 3 } },
}
function E:_wezWzory(skill, lista_) -- po kolei, w tle; czego jeszcze nie ma, tego scena po prostu nie pokazuje. lista_: wzory z modułu, zapisane tak samo jak w WZORY
	task.spawn(function()
		for _, W in lista_ or WZORY[skill] or {} do
			local lista = {}
			for _, w in W[2] do
				while gotowe[w[1]] == "budowa" do task.wait() end
				if not gotowe[w[1]] then
					gotowe[w[1]] = "budowa"
					local ok, x = pcall(w[2])
					gotowe[w[1]] = if ok then x else nil
					if not ok then warn("Sekret, " .. w[1] .. ": " .. tostring(x)) end
				end
				if self.koniec or not gotowe[w[1]] then return end
				for _ = 1, max(1, W[3]) do
					local m = gotowe[w[1]]:Clone()
					m.Name, m.CFrame, m.Parent = W[1], DALEKO, self.dom
					table.insert(lista, m)
				end
			end
			self[W[1]] = if W[3] == 0 then lista[1] else lista
		end
	end)
end


function E.przygotuj(lista) -- buduje wzory modułu z wyprzedzeniem, żeby były gotowe od pierwszej klatki sceny
	for _, W in lista or {} do
		for _, w in W[2] do
			if gotowe[w[1]] then continue end
			gotowe[w[1]] = "budowa"
			local ok, x = pcall(w[2])
			gotowe[w[1]] = if ok then x else nil
			if not ok then warn("Wzor " .. w[1] .. ": " .. tostring(x)) end
		end
	end
end
function E:wezOtwarcie(W) -- moduł z NotatnikOtwarcia: jego kostki (ef.otwP) i wzory
	self.otwP = self:dodaj(W.kostek)
	if W.wzory then self:_wezWzory(nil, W.wzory) end
end
function E:wezNajlepsze(M) -- moduł z NotatnikNajlepsze: jego kostki (ef.najP) i wzory
	self.najP = self:dodaj(M.kostek)
	if M.wzory then self:_wezWzory(nil, M.wzory) end
end
function E:wezTajne(skill) -- prawdziwe godło, „???” i klocki na plac: powstają w tle, gdy gracz patrzy na zwykły wynik
	self:wezGodlo(skill, true)
	self.ziemia, self.ziemCf = {}, {}
	for i = 1, ZIEM_X * ZIEM_Z do
		local k = niewidoczna("Ziemia")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.SmoothPlastic, NOC_K[i % 2 + 1]
		k.CFrame, k.Parent = DALEKO, self.dom
		self.ziemia[i], self.ziemCf[i] = k, DALEKO
	end
	if skill == "final" then
		self.papier, self.papCf = {}, {}
		for i = 1, 2 * PAPIERU do
			local k = niewidoczna("Papier")
			k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.SmoothPlastic, BIEL_KARTKI
			k.Size, k.CFrame, k.Parent = V3(40, PAPIER_WYS + 0.02, 0.4), DALEKO, self.dom
			self.papier[i], self.papCf[i] = k, DALEKO
		end
	end
	self:_wezWzory(skill)
end
function E:_rozpad(skill) -- zwykły wynik przestaje istnieć: jego godło rozsypuje się na kostki
	self.rozpadl, self.rozP, self.barwyZ = true, self.godW, self.barwyS
	if self.godlo then self.godlo:Destroy() end
	self.godlo, self.godlo2, self.godOd, self.godW, self.barwyS = self.godlo2, nil, nil, nil, nil
	local x = TAJNE[skill] or TAJNE.geneza -- mrok od razu ma barwy swojego sekretu
	for i, k in self.noc do k.Color = (if x.rzedy then x.rzedy[(i - 1) // NOC_X + 1] else x.noc)[i % 2 + 1] end
	for i, k in self.ziemia or {} do k.Color = if skill == "final" then (if i % 2 == 0 then SZARY else SZARY:Lerp(BIEL, 0.25)) else x.noc[i % 2 + 1] end
	self.zalewa = x.zalewa
end
function E:wezGodlo(skill, tajne) -- w tle; scena nie czeka: gdy siatka jest gotowa po wybuchu, godło wyskoczy chwilę później
	task.spawn(function()
		while gotowe[skill] == "budowa" do task.wait() end
		if not gotowe[skill] then
			gotowe[skill] = "budowa"
			local ok, x = pcall(zbudujGodlo, skill)
			gotowe[skill] = if ok then x else nil
			if not ok then warn("Godlo " .. skill .. ": " .. tostring(x)) end
		end
		if self.koniec or not gotowe[skill] then return end
		local m = gotowe[skill]:Clone()
		m.Name, m.CFrame, m.Parent = "Godlo", DALEKO, self.dom
		if tajne and not self.rozpadl then self.godlo2 = m elseif not tajne and self.rozpadl then m:Destroy() else self.godlo = m end
	end)
end
-- miejsce godła w układzie kotka, bok, obrót, spłaszczenie; nil, gdy go nie widać
local function godlo(s, e)
	local o, f = s.os, s.ef
	if not o or not f.godlo then return nil end
	if e < o.GODLO then return nil end
	f.godOd = f.godOd or max(o.GODLO, if e - o.GODLO > 0.1 then e else 0)
	local q = e - f.godOd
	local nr = o.nr
	local G = s.naj and s.naj.wiersz or wierszGodla(nr, s.w.skill)
	local z = e - o.BANER -- spadający baner strąca je nad książkę
	local w = if z <= 0 then 0 else 1 - exp(-9 * z) * cos(9 * z)
	local wsch = if nr >= 6 then wyjscie(min(1, q / 0.62), 3) else 1 -- MYTHIC: wschodzi znad książki jak słońce, z jednym obrotem, i przez resztę pokazu stoi przodem
	local p = (G[7] or V3(0, 5, -4.5)):Lerp(G[1], wsch):Lerp(G[3], w) + V3(0, (if nr >= 6 then 0.3 * (1 - min(1, w)) else 0) * sin(2.4 * q) + 0.09 * sin(1.9 * e), 0)
	local bok = mix(G[2] * (0.25 + 0.75 * wsch), G[4], min(1, w)) * (1 - exp(-10 * q) * cos(15 * q))
	local spl = 0 -- dodatnie: wyższe i węższe
	if z > 0 then spl -= 0.34 * exp(-9 * z) * cos(17 * z) * min(1, 20 * z) end
	for i = 0, 3 do -- każdy wylatujący znak odbija się od godła
		local x = e - o.ZNAK_OD - i * o.ZNAK_CO
		if x > 0 and x < 0.5 then spl -= 0.16 * exp(-13 * x) * cos(22 * x) end
	end
	local kat = -TAU * G[5] * (1 - wyjscie(min(1, q / (if nr >= 6 then 0.70 else 0.62 * (o.BANER - o.GODLO))), 3)) + 0.32 * sin(1.5 * (e - o.BANER)) * gladko(0, 0.8, z)
	local x = e - o.PELNA
	if x > 0 then -- pełna liczba: podskok z obrotem
		kat += TAU * G[6] * wyjscie(min(1, x / (0.6 + 0.08 * nr)), 3)
		p += V3(0, (0.12 + 0.05 * nr) * sin(pi * min(1, x / 0.42)), 0)
		bok *= 1 + (0.06 + 0.035 * nr) * exp(-5 * x) * cos(11 * x)
	end
	if s.zo then -- wpada w kotka razem ze światłem
		local u = gladko(0.06, 0.42, e - s.zo)
		p, bok, kat = p:Lerp(V3(0, 3.3, -0.9), u) + V3(0, 0.9 * sin(pi * u), 0), bok * (1 - u), kat + 7 * u
	end
	return p, bok, kat, spl
end

---------------------------------------------------------------- jedna klatka
local SCENY = { otchlan = "_otchlan", lotos = "_lotos", geneza = "_geneza", sen = "_sen", final = "_mrok" } -- [skill] = co widać od rozpadu do wybuchu
local FINALY = { banki = "_otchlanFinal", platki = "_lotosFinal", galaktyka = "_genezaFinal" } -- [ruch] = własny pokaz od wybuchu
local function obwod(u) -- punkt na brzegu kwadratu o połowie boku 1; u: bok (0–4) i miejsce na nim
	local b, m = u // 1 % 4, u % 1 * 2 - 1
	return if b == 0 then V3(m, 1, 0) elseif b == 1 then V3(1, -m, 0) elseif b == 2 then V3(-m, -1, 0) else V3(-1, m, 0)
end
-- s: scena z Notatnik.luau (e, cf, os, w, K, szcz, krok, cisza, nap, sila, tempo, zo, gdzie, kamP)
function E:rysuj(s)
	local e, cf, o = s.e, s.cf, s.os
	if o and o.ROZPAD and not self.rozpadl then self:_rozpad(s.w.skill) end
	local Z = o and o.T
	if Z and e > Z.RYSA then e = Z.RYSA end -- SECRET: zwykły wynik zastyga razem z każdą kostką w powietrzu
	local nr = if o then o.nr else 0
	local taj = if nr == 8 then TAJNE[s.w.skill] or TAJNE.geneza else nil
	local M = MOC[max(1, nr)]
	local sr = cf * KSIAZKA
	local n = cf:VectorToWorldSpace(NORM)
	local wyb = if o then e - o.WYBUCH else -1
	local fin = if o then e - o.PELNA else -1
	local zam = if s.zo then e - s.zo else -1
	local ga = (if s.zo then 1 - gladko(0, 0.3, zam) else 1) * gladko(s.OTW, s.OTW + 0.12, e)
	local st, sz, kr, ci = s:stopien(), s.szcz, s.krok or 0, s.cisza
	table.clear(self.cfy)

	---- barwa: strony, lampa i kostki świecą tym samym światłem
	local kol, barwi, puls = s:swiatlo()
	if wyb > 0 then barwi = mix(min(0.80, 0.30 + 0.09 * nr), 0.85, exp(-3 * wyb)) end
	barwi *= ga
	local tj = if o and o.ROZPAD then o else Z -- SECRET: jego chwile
	local mr = if o and o.ROZPAD then gladko(o.ROZPAD, o.ROZPAD + 0.5, e) else 0
	local budzi = if s.mrok then gladko(o.WSTECZ, o.PYTAJ, e) else 1 -- światło wraca do książki, gdy strony lecą wstecz
	local wolno = 1 - gladko(1.2, 2.4, s.tempo) -- przyspieszona scena przygasa i podjeżdża słabiej, żeby nic nie błyskało
	local gasnie = if wyb < 0 then (0.30 + 0.42 * wolno) * ci else 0 -- w ciszy strony ciemnieją, zostaje tylko punkt światła na grzbiecie
	if s.mrok then gasnie = max(gasnie, mr * (0.72 - 0.62 * budzi)) end
	if kol ~= self.kolS or abs(barwi - (self.barwiS or -1)) > 0.01 or abs(gasnie - (self.gasnieS or -1)) > 0.004 then
		self.kolS, self.barwiS, self.gasnieS = kol, barwi, gasnie
		local k, ok = BIEL:Lerp(kol, barwi):Lerp(MROK, gasnie), BIEL:Lerp(kol, 0.45 * barwi):Lerp(MROK, gasnie)
		for _, kart in s.m.kartki do for _, x in ipairs(kart) do Cegielki.barwa(x, k) end end -- strony mają obrazek, więc samo Color nic by nie zmieniło
		for _, c in s.m.okl do Cegielki.barwa(c.m, ok) end
		self.lampa.Color = if wyb > 0 then kol:Lerp(BLYSK, 0.45) else kol
		self.tony = { kol:Lerp(BLYSK, 0.62), kol:Lerp(BLYSK, 0.25), kol }
	end
	local T = self.tony
	if nr > 0 and wyb > 0 and not self.barwyS then -- po wybuchu dochodzą barwy skilla
		local a = Skille.A[s.w.skill]
		local rz = Katalog.RZADKOSCI[s.w.rzadkosc]
		local r = rz.kolor
		self.zloto = L.E(Katalog.RZADKOSCI.legendary.kolor)
		if nr == 8 then
			local x = TAJNE[a.id] or TAJNE.geneza
			self.barwyS = { self.zloto, L.E(RGB(255, 226, 132)), L.E(x.b[1]), L.E(x.b[2]), L.E(x.b[3] or x.b[1]), self.zloto }
			if x.wybuch then for i, k in x.wybuch do self.barwyS[i] = L.E(k) end end
		else self.barwyS = { r, rz.kolor2 or r:Lerp(BIEL, 0.45), L.E(a.a), a.a:Lerp(BIEL, 0.3), L.E(a.b), rz.kolor2 or r } end
	end
	local S = self.barwyS

	---- siła światła: rośnie z napięciem i szczeblem, w ciszy przygasa, przy wybuchu uderza, potem zostaje tym mocniejsza, im rzadszy skill
	local sila
	if s.mrok then
		sila = mix(0.45, 0.04, mr) + 1.0 * budzi * (1 - 0.75 * ci) + 0.8 * exp(-6 * abs(e - o.PYTAJ))
	elseif wyb < 0 then
		sila = (0.34 + 0.30 * s.nap + 0.09 * sz + 0.36 * puls) * (1 - 0.80 * ci)
	else
		sila = 0.30 + 0.12 * nr + (0.75 + 0.10 * nr) * exp(-4.5 * wyb) + (if fin > 0 then 0.16 * nr * exp(-3 * fin) else 0)
	end
	sila *= ga
	self.latarnia.CFrame = CF(sr + n * 1.5)
	self.lampa.Brightness = 2.0 * sila

	---- świat przygasa z każdym szczeblem; po wybuchu rozjaśnia się tym wolniej, im rzadszy skill, a przy MYTHIC noc zostaje do końca
	local ciemno = gladko(0.45, 1.25, e) * (0.62 + 0.15 * sz) * (1 + 0.40 * wolno * ci)
	if wyb > 0 then ciemno = mix(M.noc, self.ciemnoW or 1, exp(-(5 - 0.55 * nr) * wyb)) else self.ciemnoW = ciemno end
	local rysy = 0
	if tj then -- z każdą rysą świat gaśnie o stopień (powoli, bez mrugania), po rozpadzie zapada mrok
		for i = 1, 3 do rysy += gladko(tj.RYSY[i], tj.RYSY[i] + 0.4, s.e) / 3 end
		if Z then ciemno += 0.66 * rysy else ciemno = mix(mix(M.noc + 0.66, 1.15, mr), M.noc, if wyb > 0 then 1 - exp(-1.6 * wyb) else 0) end
	end
	if s.zo then ciemno *= ga end
	local cc = self.cc
	cc.Enabled = ciemno > 0.01
	cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.09 * ciemno, 0.06 * ciemno, 0.08 * ciemno, BIEL:Lerp(NOC:Lerp(kol, if wyb > 0 then 0.04 * nr * exp(-4 * wyb) else 0.05 * sz), min(1.25, ciemno)) -- po wybuchu noc jest fioletowa, inaczej złoty lew robi się czerwony

	if s.mrok or Z and rysy > 0 then -- mrok przygasza też samego kotka, ale na „???” wraca światło, więc złoto jest złote
		local x = if Z then 0.55 * rysy else mix(0.55, taj.mrok or 1, mr) * (1 - 0.92 * gladko(o.WSTECZ_K - 0.5, o.PYTAJ + 0.1, e))
		cc.TintColor, cc.Brightness = cc.TintColor:Lerp(RGB(118, 112, 158), 0.85 * x), cc.Brightness - 0.05 * x
		if s.mrok then cc.TintColor = cc.TintColor:Lerp(taj.odcien or RGB(255, 236, 214), 0.75 * gladko(o.WSTECZ_K - 0.5, o.PYTAJ + 0.1, e)) end
	elseif nr == 8 and wyb > 0 then
		cc.TintColor = cc.TintColor:Lerp(taj.odcien or RGB(255, 240, 224), 0.75) -- fioletowa noc brudziłaby złoto i biel lotosu
	end

	if taj and taj.ruch == "kartki" and o.ROZPAD then -- FINAL CHAPTER: świat jest czarno-biały, dopóki kartka się nie rozedrze
		local m = mr * (if wyb > 0 then 1 - gladko(0.04, 0.60, wyb) else 1)
		cc.Enabled = true
		cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = mix(cc.Brightness, 0.02, m), mix(cc.Contrast, 0.20, m), mix(cc.Saturation, -1, m), cc.TintColor:Lerp(BIEL, m)
	end

	---- godło
	local gp, gb, gk, spl = godlo(s, e)
	local gsw
	if self.godlo then
		if gp and gb > 0.05 then
			gsw = cf * gp
			local ku = (s.kamP or gsw + n) - gsw
			local gz = (ku * V3(1, 0.62, 1)).Unit
			local gx = Y:Cross(gz).Unit
			self.godlo.Size = V3(gb * (1 - 0.6 * spl), gb * (1 + spl), gb)
			self.godlo.CFrame = CFrame.fromMatrix(gsw, gx, gz:Cross(gx), gz) * KAT(0, gk, 0)
		elseif self.godW then
			self.godlo.CFrame = DALEKO
		end
	end
	self.godW = gsw
	local srG = gsw or cf * (s.naj and s.naj.wiersz or wierszGodla(nr, s.w and s.w.skill))[1]

	if zam > 0 then
		self:_znika(s, zam)
		self:_zamknijTajne(s, gsw, gb, e)
	elseif s.mrok then self[SCENY[s.w.skill] or "_geneza"](self, s, e, o, ci)
	elseif s.wl and e < 1 then s.wl.rysuj(self, s, s:odPoczatku(), T) -- własne otwieranie ma całą pulę
	elseif e < s.BUCH then self:_zamkniety(s, e, T)
	elseif wyb < 0 and s.naj and e >= o.AKT then s.naj.rysuj(self, s, e - o.AKT, wyb, { zam = zam }) -- tak samo własny akt
	elseif wyb < 0 then self:_napiecie(s, e, st, sz, kr, ci, sila, ga, T)
	else self:_final(s, e, wyb, fin, nr, M, S, srG, gb or 0)
	end
	-- a potem moduły dorysowują resztki już tylko własnymi kostkami
	if s.wl and e >= 1 and zam <= 0 and s.wl.ogon and s:odPoczatku() < s.wl.czas + s.wl.ogon then s.wl.rysuj(self, s, s:odPoczatku(), T) end
	if s.naj and o and wyb >= 0 and (zam > 0 or not s.naj.finalWlasny) then s.naj.rysuj(self, s, e - o.AKT, wyb, { zam = zam, fin = fin, g = e - o.GODLO, gb = gb or 0, srG = srG }) end
	if s.naj and s.naj.odcien and o and e >= o.AKT then cc.TintColor = cc.TintColor:Lerp(s.naj.odcien, 0.7 * gladko(0, 0.4, e - o.AKT) * (if zam > 0 then ga else 1)) end
	if o and o.ROZPAD then
		if wyb > 0 and not self.nocS then
			self.nocS = true
			if taj.ruch == "kartki" then for i, k in self.ziemia do k.Color = taj.noc[i % 2 + 1] end end -- pod białą kartką plac był szary
		end
		if self.papier then self:_papier(s, e - o.ROZPAD, wyb, zam) end
		self:_noc(s, e - o.ROZPAD - 0.10, zam)
	elseif s.naj and s.naj.noc and e >= o.AKT then -- własny akt od razu ma za sobą ścianę w swoich barwach
		if not self.nocS then
			self.nocS = true
			for i, k in self.noc do k.Color = s.naj.noc[i % 2 + 1] end
		end
		self:_noc(s, e - o.AKT, zam)
	elseif nr >= 6 and wyb > 0 then self:_noc(s, wyb, zam)
	end
	self:_oddaj()
end

local function iskra(self, i, tor, y, ogon, bok, kr, k1, k2) -- kostka i mniejsza za nią
	self:_kostka(2 * i - 1, CF(tor(y)) * kr, bok, k1)
	self:_kostka(2 * i, CF(tor(y - ogon)) * kr, 0.55 * bok, k2)
end

function E:_najFinal(s, e, o, wyb, tw, fin, g, gb, srG, ekran) -- moduł najlepszego skilla rysuje cały pokaz od wybuchu sam
	s.naj.rysuj(self, s, e - o.AKT, wyb, { zam = -1, tw = tw, fin = fin, g = g, gb = gb, srG = srG, ekran = ekran })
end
---- światło zeszytu wpada spiralą w kotka
function E:_znika(s, zam)
	local cf, prawo = s.cf, s.cf.XVector
	local gdzie, serce = cf * s.gdzie, cf * V3(0, 3.3, -0.9)
	for i = 1, PAR do
		local y = (zam - 0.16 - 0.10 * los(i, 5)) / 0.24
		if y > 0 and y < 1 then
			iskra(self, i, function(z)
				local w = clamp(z, 0, 1)
				local a, r = TAU * (i / PAR + 0.7 * w), 1.5 * sin(pi * min(1, w + 0.12)) ^ 0.8
				return gdzie:Lerp(serce, w * w) + prawo * (r * cos(a)) + V3(0, r * sin(a), 0)
			end, y, 0.12, 0.28 * min(1, 6 * y) * (1 - 0.6 * y), KAT(3 * s.e + i, 2 * s.e, 0), self.tony[i % 3 + 1], self.tony[2])
		end
	end
end
---- zamknięty zeszyt: światło sypie się ze szpar, najpierw spod pachy, potem smugą w locie
function E:_zamkniety(s, e, T)
	local gdzie = s.cf * s.gdzie
	for i = 1, 12 do
		local y = (e + 0.3 * los(i, 2)) % 0.3 / 0.3
		local kier = V3(los(i, 6) - 0.5, los(i, 7) - 0.3, los(i, 8) - 0.5) * 2.6
		iskra(self, i, function(z) return gdzie + kier * (0.35 + max(0, z)) end, y, 0.2, 0.26 * gladko(0, 0.1, e) * min(1, 6 * y) * (1 - y) ^ 0.7, KAT(3 * e + i, 2 * e, 0), T[i % 3 + 1], T[1])
	end
end

---- AKT 1: kartki lecą, każdy szczebel dokłada warstwę
function E:_napiecie(s, e, st, sz, kr, ci, sila, ga, T)
	local cf, o = s.cf, s.os
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n) -- układ stron: X w prawo, Y w górę strony, Z do czytającego
	local peka = o and o.PEKA and e > o.PEKA -- MYTHIC: złoto nie wytrzymuje
	local pk = if peka then gladko(0, 0.7, e - o.PEKA) else 0
	local czerwien = if o and o.PEKA then s:szczebel(if o.nr >= 7 and st >= 6 then 7 else 6).kolor else BLYSK -- barwa szczebla, który właśnie rozsadza poprzedni
	local TEM = TEMATY[s.m.id]
	local tem = if TEM then 1 - gladko(2.2, 2.8, sz) else 0 -- własny charakter notatnika ustępuje, gdy bęben wchodzi na niebieską

	-- pierwsza ramka: drży dookoła stron, a w ciszy zbiega się do jednej kostki na grzbiecie
	local zbieg = (1 - 0.92 * ci) * (1 + 0.26 * kr)
	for i = 1, W_RAMCE do
		local p = obwod(i / W_RAMCE * 4 + 0.16 * e) * V3(2.35, 1.75, 0) * zbieg + V3(0, 0, 0.25 + 0.12 * sin(e * 3 + i * 1.9))
		self:_kostka(OD_RAMKI + i, plasko * CF(p), (0.10 + 0.022 * sz + 0.05 * sin(e * 4.4 + i * 2.4) + 0.12 * kr) * min(1.4, 0.5 + sila) * ga, T[i % 3 + 1])
	end
	-- druga: przy otwarciu i przy każdym szczeblu rozchodzi się falą, od rzadkich zostaje i wiruje coraz szybciej
	local od = if st > 0 then e - s:strona(s:swieci()) else e - s.BUCH
	local x = od / (0.40 + 0.03 * st)
	if peka then x = ((e - o.PEKA) % 0.36) / 0.36 end -- pęka: fala za falą
	for i = 1, W_RAMCE do
		local q = obwod(i / W_RAMCE * 4)
		if x < 1 and (st ~= 1 or peka) then
			local jak = if peka then max(6, st) else st
			self:_kostka(OD_RAMKI2 + i, plasko * CF(q * (0.9 + (1.9 + 0.55 * jak) * wyjscie(x)) + V3(0, 0, 0.4)), (0.20 + 0.045 * jak) * (1 - x) ^ 0.7, if peka then czerwien else T[i % 3 + 1])
		elseif tem > 0.02 then
			local w = tem * ga * gladko(0, 0.4, e - s.BUCH - 0.35) * (1 - ci)
			local k = TEM.b[i % #TEM.b + 1]
			if w < 0.05 then continue end
			if TEM.ramka == "zorza" then -- dwie zasłony światła falują po obu stronach książki, od zieleni przy łapkach do fioletu u góry
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local u = j / (W_RAMCE / 2 - 1)
				local h = (0.95 + 0.42 * sin(2.1 * e + 4.4 * u + str) + 0.22 * sin(3.7 * e - 7 * u)) * w
				self:_plytka(OD_RAMKI2 + i, plasko * CF(str * (2.15 + 0.5 * h + 0.16 * sin(1.6 * e + 4 * u)), 3.6 * u - 1.75, 0.3 + 0.25 * sin(1.6 * e + 5 * u)), V3(h, 0.34 * w, 0.10), TEM.b[clamp(floor(u * 3 + 0.35 * sin(0.9 * e)), 0, 2) + 1])
			elseif TEM.ramka == "neon" then -- osiem świateł z ogonem mknie po torze ze schodków
				local wz, og = (i - 1) // 2, (i - 1) % 2
				local q2 = obwod(wz / 8 * 4 + 1.05 * e * (if wz % 2 == 0 then 1 else -1) - 0.13 * og * (if wz % 2 == 0 then 1 else -1))
				local pion = abs(q2.X) > 0.999
				self:_plytka(OD_RAMKI2 + i, plasko * CF(q2 * V3(2.62, 1.92, 0) + V3(0, 0, if wz % 2 == 0 then 0.35 else 0.15)), (if pion then V3(0.18, 0.62, 0.14) else V3(0.62, 0.18, 0.14)) * (w * (1 - 0.4 * og)), if wz % 2 == 0 then TEM.b[1] else TEM.b[2])
			elseif TEM.ramka == "szlam" then -- limonkowy szlam ścieka z górnego brzegu, po bokach najniżej; cztery krople odrywają się i spadają
				if i <= 12 then
					-- cztery kostki leżą na górnym brzegu, osiem wąskich sopli zwisa z nich nierówno
					local sopel = i > 4
					local x = if sopel then 0.52 * (i - 8.5) + 0.10 * (los(i, 4) - 0.5) else 1.0 * (i - 2.5)
					local dl = (if sopel then 0.42 + 0.80 * abs(x / 1.82) ^ 4 + 0.62 * los(i, 1) + 0.14 * sin(1.9 * e + 5 * los(i, 2)) else 0.26 + 0.04 * sin(1.5 * e + i)) * wyjscie(clamp((e - s.BUCH - 0.3 - 0.4 * los(i, 3)) / 0.7, 0, 1), 3) * w
					self:_plytka(OD_RAMKI2 + i, plasko * CF(x, 1.50 - dl / 2, if sopel then 0.24 else 0.19), V3((if sopel then 0.23 else 1.02) * w, dl, if sopel then 0.16 else 0.20), if i % 4 == 2 and sopel then RGB(78, 190, 44) else TEM.b[1])
				else
					local y = (e * 0.8 + 0.27 * i) % 1
					local str = if i % 2 == 0 then 1 else -1
					self:_kostka(OD_RAMKI2 + i, plasko * CF(str * (1.95 - 0.34 * (i // 2 % 2)), 0.2 - 2.2 * y * y, 0.28), 0.24 * w * min(1, 5 * y) * (1 - y) ^ 0.5, if i < 15 then TEM.b[1] else TEM.b[2])
				end
			elseif TEM.ramka == "smok" then -- mały smok z łusek obiega strony, a dookoła lecą płatki wiśni
				if i <= 11 then
					local z = 0.62 * e - 0.072 * (i - 1)
					local q2 = obwod(z % 4)
					local fala = 0.10 * sin(9 * z)
					local pion = abs(q2.X) > 0.999
					local b = (if i == 1 then 0.50 elseif i == 2 then 0.30 else 0.40 - 0.022 * i) * w
					self:_kostka(OD_RAMKI2 + i, plasko * CF(q2 * V3(2.18, 1.58, 0) + (if pion then V3(fala, 0, 0) else V3(0, fala, 0)) + V3(0, 0, 0.36)), b, if i == 1 then TEM.b[1] elseif i % 3 == 2 then TEM.b[3] else TEM.b[2])
				else
					local y = (0.42 * e + los(i, 2)) % 1
					local r = V3((los(i, 3) - 0.5) * 6.4 + 0.5 * sin(3 * e + i), 2.6 - 4.6 * y, 0.6 + 0.6 * los(i, 4))
					self:_plytka(OD_RAMKI2 + i, plasko * CF(r) * KAT(1.6 * e + i, 1.1 * e, 2 * e + i), V3(0.40, 0.30, 0.08) * (w * min(1, 6 * y, 6 * (1 - y))), RGB(255, 112, 160))
				end
			else -- wieniec: po osiem listków z każdej strony, rosną od dołu i kołyszą się
				local str, j = if i % 2 == 0 then 1 else -1, (i - 1) // 2
				local a = -0.95 + 0.27 * j
				local r = V3(str * cos(a) * 3.05, sin(a) * 2.2, 0.3 + 0.08 * sin(2.4 * e + j))
				local ros = gladko(0.05 * j, 0.05 * j + 0.35, e - s.BUCH - 0.35)
				self:_plytka(OD_RAMKI2 + i, plasko * CF(r) * KAT(0, 0, str * (a - 0.75 + 0.14 * sin(1.8 * e + 0.6 * j))), V3(0.20, 0.52, 0.12) * (w * ros), if j % 3 == 2 then TEM.b[3] else TEM.b[1])
			end
		elseif sz > 2.5 then
			local a = 0.55 * (sz - 2.2) * e
			local c, z = cos(a), sin(a)
			local r = V3(q.X * c - q.Y * z, q.X * z + q.Y * c, 0) * (2.7 + 0.10 * sz) * (1 - 0.92 * ci)
			self:_kostka(OD_RAMKI2 + i, plasko * CF(r + V3(0, 0, 0.1)) * KAT(0, 0, a), (0.07 + 0.045 * (sz - 2.5)) * (0.75 + 0.25 * sin(e * 5 + i * 1.57)) * ga * gladko(2.5, 3, sz), T[i % 3 + 1])
		end
	end
	if ci > 0 then self:_kostka(PUNKT, plasko * CF(0, 0, 0.5) * KAT(0, 0, 2.5 * e), mix(0.1, 0.36, ci) * (1 + 0.08 * sin(e * 60)), if s.K and st >= 6 then czerwien else BLYSK) end

	-- snopy z grzbietu: od niebieskich, przy złotych sięgają nad kotka
	local g3 = gladko(2.3, 3, sz)
	if g3 > 0 then
		for i = 1, SNOPOW do
			local bok = (i - (SNOPOW + 1) / 2) * (0.42 + 0.05 * sz)
			local od2 = V3(bok, 0.35 * sin(i * 2.4), 0)
			local dlg = (1.0 + 0.62 * (sz - 2) + 1.6 * pk) * (1 - 0.95 * ci)
			local kier = V3(bok * (0.8 + 0.32 * dlg), 0, dlg)
			for j = 1, W_SNOPIE do -- kostki płyną w górę snopa i maleją
				local y = (j + (0.8 + 0.25 * sz) * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
				self:_kostka(OD_SNOPOW + (i - 1) * W_SNOPIE + j, plasko * CF(od2 + kier * y), g3 * (0.16 + 0.045 * sz) * min(1, 6 * y) * (1 - y) ^ 0.55 * (1 - 0.8 * ci) * ga, if peka and (i + j) % 2 == 0 then czerwien else T[(i + j) % 3 + 1])
			end
		end
	end

	-- iskry: im wyżej, tym gęściej
	local ile = 2 + 3 * s.nap + 1.7 * sz
	local od1 = if pk > 0 then KARTEK // 2 + 1 else 1
	for i = od1, PAR do
		if i - od1 >= ile * (1 - ci) then break end
		local ZYCIE = 0.7 + 0.5 * los(i, 1)
		local y = ((e + 3 * los(i, 2)) % ZYCIE) / ZYCIE
		local nr = (e + 3 * los(i, 2)) // ZYCIE + i * 7
		iskra(self, i, function(z)
			local bok = (los(nr, 3) - 0.5) * 2.8 * (0.55 + 0.6 * z) + 0.22 * sin(z * 5 + i)
			return sr + prawo * bok + wg * ((los(nr, 4) - 0.5) * 1.8 + 0.8 * z) + n * (0.1 + (1.7 + 1.1 * los(nr, 5)) * (1 - (1 - z) ^ 2))
		end, y, 0.09, ga * (0.20 + 0.015 * sz) * min(1, y * 8) * (1 - y) ^ 0.8, KAT(3 * e + i, 2 * e + 2 * i, 0), if peka and i % 2 == 0 then czerwien elseif tem > 0.5 and i % 3 ~= 0 then TEM.b[i % #TEM.b + 1] else T[i % 3 + 1], T[1])
	end
	if pk > 0 then self:_wicher(s, e, pk * (1 - 0.6 * ci), 2.6 + 0.5 * pk, 7.5) end
end

---- MYTHIC: noc z klocków: od środka na boki, każdy klocek rośnie z przeskokiem; przy zamykaniu maleją
function E:_noc(s, wyb, zam)
	local u0 = if zam > 0 then 1 - gladko(0, 0.34, zam) else wyb
	if self.nocU == u0 or (zam <= 0 and (self.nocU or 0) > 1.2) then return end -- stoi
	self.nocU = u0
	for i, k in self.noc do
		local x, y = (i - 1) % NOC_X - (NOC_X - 1) / 2, (i - 1) // NOC_X
		local u = if zam > 0 then u0 else wyjscie(clamp((wyb - 0.04 - 0.07 * abs(x) - 0.06 * y) / 0.34, 0, 1), 3)
		local kat = rad(-13 * x)
		if u < 0.03 then self.nocCf[i] = DALEKO continue end
		local pod = 0
		if self.zalewa and zam <= 0 then -- głębia nie układa się z klocków, tylko podnosi od dołu razem z taflą
			u = 1
			pod = -36 * (1 - gladko(0, 1.05, wyb))
		end
		local bok, gora = if abs(x) > 1.5 then NOC_BOK else 0, if y == NOC_Y - 1 then NOC_GORA else 0
		self.nocCf[i] = s.cf * CF(x * (NOC_SZER - 0.6), (y + 0.42) * NOC_WYS + pod, NOC_Z + 1.6 * x * x) * KAT(0, kat, 0) * CF(math.sign(x) * bok / 2 * u, gora / 2 * u, 0)
		k.Size = V3((NOC_SZER + bok) * u, (NOC_WYS + gora) * u, 1.5)
	end
	for i, k in self.ziemia or {} do -- SECRET: ciemne klocki rozchodzą się spod kotka po całym placu
		local x, y = (i - 1) % ZIEM_X - (ZIEM_X - 1) / 2, (i - 1) // ZIEM_X
		local u = if zam > 0 then u0 else wyjscie(clamp((wyb - 0.02 - 0.10 * abs(x) - 0.10 * y) / 0.40, 0, 1), 3)
		if u < 0.03 then self.ziemCf[i] = DALEKO continue end
		self.ziemCf[i] = s.cf * CF(x * 15, 0.04 - 0.5 * 0.8, 6 - 12 * y)
		k.Size = V3(15 * u, 0.8, 12 * u)
	end
	if self.ziemia then workspace:BulkMoveTo(self.ziemia, self.ziemCf, Enum.BulkMoveMode.FireCFrameChanged) end
	workspace:BulkMoveTo(self.noc, self.nocCf, Enum.BulkMoveMode.FireCFrameChanged)
end

---- MYTHIC: wyrwane kartki krążą dookoła kotka
function E:_wicher(s, e, sila, promien, wys)
	local cf = s.cf
	local t = e - s.os.PEKA
	for i = 1, KARTEK do
		local h = (i * 0.618 + 0.16 * t) % 1
		local a = TAU * i / KARTEK + 2.1 * t + 1.6 * h
		local r = promien * (0.85 + 0.30 * los(i, 3) + 0.35 * h)
		local p = V3(r * cos(a), 0.6 + wys * h, r * sin(a) - 1.4)
		local b = sila * min(1, 8 * h, 8 * (1 - h))
		if s.kamP then b *= gladko(2.6, 5.4, (cf * p - s.kamP).Magnitude) end -- tuż przed kamerą kartka maleje, żeby nie zasłaniała godła
		self:_plytka(i, cf * CF(p) * KAT(0.5 * sin(3 * t + i), -a, 0.7 + 0.5 * sin(2.3 * t + 2 * i)), V3(0.95 * b, 1.25 * b, 0.07), if i % 3 == 0 then BLADE[6] else KREM)
	end
end

---- SECRET: ruch, po którym poznaje się skill; g: 0–1, jak mocno już widać. Zajmuje wszystkie kostki iskier.
function E:_ruch(s, e, g)
	local cf = s.cf
	local x = TAJNE[s.w.skill] or TAJNE.geneza
	local B = self.tajneB
	if not B then
		B = {}
		for i, k in x.b do B[i] = L.E(k) end
		self.tajneB = B
	end
	local q = e - s.os.ZNAK_OD
	for i = 1, 2 * PAR do
		local p, roz, kr
		local kol = B[i % #B + 1]
		if x.ruch == "platki" then -- białe płatki opadają, kołysząc się; jeden jest czerwony, większy i spada najwolniej
			local jeden = i == 1
			local ZYCIE = if jeden then 9 else 4.6 + 2.4 * los(i, 1)
			local h = (q / ZYCIE + (if jeden then 0.02 else los(i, 2))) % 1
			local bok = if jeden then 3.3 else (los(i, 3) - 0.5) * 21
			local kol2 = sin(1.5 * q + 6 * los(i, 4))
			p = V3(bok + 1.1 * kol2, 13.5 - 13.5 * h, if jeden then -4.6 else -3 - 13 * los(i, 5))
			roz = V3(0.50, 0.74, 0.08) * ((if jeden then 1.7 else 1.0 + 0.6 * los(i, 6)) * min(1, 9 * h, 9 * (1 - h)))
			kr = KAT(0.9 + 0.5 * kol2, 0.8 * q * (if i % 2 == 0 then 1 else -1) + i, 0.8 * kol2)
			if jeden then kol = L.E(x.jeden) end
		elseif x.ruch == "banki" then -- bąble i złote gwiazdy płyną w górę po bokach i za godłem, kołysząc się; nigdy przed nim
			local h = (q / (3.6 + 2.0 * los(i, 1)) + los(i, 2)) % 1
			p = V3((if i % 2 == 0 then 1 else -1) * (3 + 13 * los(i, 5)) + 0.6 * sin(2.4 * q + i), -0.5 + 18 * h, -14 - 4 * los(i, 6))
			local b = (0.34 + 0.52 * los(i, 3)) * min(1, 7 * h, 7 * (1 - h))
			roz, kr = V3(b, b, b), KAT(0, 0.8 * q + i, 0)
		elseif x.ruch == "sen" then -- gwiazdy oddychają w miejscu, a dwie spadają powoli z ogonem
			if i > 20 then
				local g2, j = (i - 21) // 4, (i - 21) % 4
				local h = (q / 3.6 + 0.5 * g2 + 0.06) % 1
				local u = h - 0.028 * j
				p = V3(mix(15, -15, u), 17.5 - 9 * u - 2.5 * g2, -13)
				local b = 0.62 * (1 - 0.22 * j) * min(1, 9 * max(0, u), 7 * (1 - h))
				roz, kr, kol = V3(b, b, b), CF(), if j == 0 then B[3] else B[2]
			else
				local a = los(i, 2)
				p = V3((if i % 2 == 0 then 1 else -1) * (5 + 11 * los(i, 1)), 2.5 + 15 * a, -14)
				local b = (0.34 + 0.42 * los(i, 3)) * (0.72 + 0.28 * sin((1.1 + los(i, 4)) * q + 6 * a))
				roz, kr = V3(b, b, b), CF()
			end
		elseif x.ruch == "kartki" then -- wyrwane strony mangi opadają; na każdej jest pasek tuszu
			local j = (i + 1) // 2
			local ZYCIE = 4.4 + 2.2 * los(j, 1)
			local h = (q / ZYCIE + los(j, 2)) % 1
			local k2 = sin(1.6 * q + 6 * los(j, 4))
			local b = (0.95 + 0.5 * los(j, 6)) * min(1, 9 * h, 9 * (1 - h))
			p = V3((los(j, 3) - 0.5) * 24 + 1.2 * k2, 15 - 15 * h, -4 - 9 * los(j, 5))
			kr = KAT(0.5 + 0.7 * k2, 0.6 * q * (if j % 2 == 0 then 1 else -1) + j, 0.6 * k2)
			if i % 2 == 1 then roz = V3(1.0, 1.4, 0.06) * b
			else
				kr *= CF(0, 0.16 * b, 0)
				roz, kol = V3(0.72, 0.62, 0.10) * b, TUSZ2
			end
		end
		if s.kamP then roz *= gladko(3.0, 6.0, (cf * p - s.kamP).Magnitude) end
		self:_plytka(i, cf * CF(p) * kr, roz * g, kol)
	end
end

---- FINAL CHAPTER, od rozpadu zwykłego wyniku do wybuchu prawdziwego
function E:_mrok(s, e, o, ci)
	local cf = s.cf
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n)
	local zl, jz = TUSZ, TUSZ2
	local q = e - o.ROZPAD
	local w = e - o.WSTECZ
	local GWIAZDA = V3(0, 8.1, -4.6) -- tu wpadają na siebie znaki zapytania; stąd światło znaków nazwy

	if q < 0.9 then -- zwykłe godło rozsypuje się i spada na plac
		local S = self.barwyZ or self.tony
		local skad = self.rozP or cf * V3(0, 6.3, -4.2)
		for i = 1, 2 * PAR do
			local u = q / (0.60 + 0.28 * los(i, 1))
			if u < 1 then
				local a, v = TAU * (i * 0.618 % 1), 1.6 + 2.6 * los(i, 2)
				local p = skad + prawo * (v * cos(a) * u) + V3(0, (1.6 * sin(a) + 1.5) * u - 6.2 * u * u, 0) + n * (0.8 * los(i, 3) * u)
				self:_kostka(i, CF(p) * KAT(5 * u + i, 3 * u, 0), (0.24 + 0.18 * los(i, 5)) * (1 - u) ^ 0.5, S[i % #S + 1])
			end
		end
	elseif e < o.PYTAJ then -- czas się cofa: światło z całego placu wraca spiralą do książki, coraz gęściej
		local gest = gladko(-0.2, o.WSTECZ_K - o.WSTECZ, w) * (1 - gladko(o.WSTECZ_K, o.WSTECZ_K + 0.25, e))
		for i = 1, PAR do
			local ZYCIE = 1.5 -- czarne krople na białej kartce migotałyby, więc jest ich mniej i płyną wolniej
			if i % 3 ~= 1 then continue end
			local c = (e + 3 * los(i, 2)) / ZYCIE
			local y, k = c % 1, c // 1 + i * 7
			local b = gest * 1.5 - i / PAR
			if b <= 0 then continue end
			local a0, r0, h0 = TAU * los(k, 3), 3.4 + 2.2 * los(k, 4), 0.4 + 2.6 * los(k, 5)
			iskra(self, i, function(z)
				local u = clamp(z, 0, 1) ^ 1.7
				local a, r = a0 - 3.2 * u, r0 * (1 - u)
				return sr + prawo * (r * cos(a)) + wg * (r * sin(a)) + n * (h0 * (1 - u) + 0.1)
			end, y, 0.10, 0.34 * min(1, 5 * y) * (1 - 0.5 * y) * min(1, 3 * b), KAT(3 * e + i, 2 * e, 0), if i % 3 == 0 then jz else zl, zl)
		end
	else self:_kreski(s, e, o, ci, 0, 2 * PAR, gladko(o.PYTAJ, o.PYTAJ + 0.9, e))
	end

	-- ramka z kostek krąży wstecz dookoła stron i zacieśnia się; potem słucha uderzeń
	local jest = gladko(0.5, 1.1, q)
	local sc = gladko(0, o.WSTECZ_K - o.WSTECZ, w)
	for i = 1, W_RAMCE do
		local p = obwod((i / W_RAMCE * 4 - 0.25 * q - 0.25 * sc * sc) % 4) * V3(2.75 - 0.30 * sc, 2.10 - 0.25 * sc, 0) * (1 - 0.9 * ci)
		self:_kostka(OD_RAMKI + i, plasko * CF(p + V3(0, 0, 0.22)), jest * (0.07 + 0.11 * sc + 0.03 * sin(5 * e + 2 * i)) * (1 - 0.6 * ci), if i % 4 == 0 then jz else zl)
	end
	self:_kreski(s, e, o, ci, OD_SNOPOW, SNOPOW * W_SNOPIE, sc)
	if e < o.PYTAJ then return end

	-- „???”: wyskakują po jednym, wiszą, po czym wpadają na siebie i zostaje z nich jedna gwiazda
	local ku = if s.kamP then s.kamP - cf * GWIAZDA else n
	local gz = (ku * V3(1, 0.62, 1)).Unit
	local gx = Y:Cross(gz).Unit
	local ekran = CFrame.fromMatrix(cf * GWIAZDA, gx, gz:Cross(gx), gz)
	local zb = clamp((e - o.ZNIKA) / 0.34, 0, 1)
	for i, m in self.pyt or {} do
		local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
		if x <= 0 or zb >= 1 then
			if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
			continue
		end
		local u = wyjscie(min(1, x / 0.42), 3)
		local cel = ekran * CF((i - 2) * 3.3 * (1 - zb * zb), 0.22 * sin(3 * x) + 0.5 * exp(-5 * x) * sin(11 * x), 0)
		local bok = 4.1 * mix(0.2, 1, u) * (1 - exp(-9 * x) * cos(15 * x)) * (1 - 0.85 * zb ^ 3)
		m.Size = V3(bok, bok, bok)
		m.CFrame = cel.Rotation * KAT(0, -TAU * (1 - u) + 0.28 * sin(1.8 * x + i) + 5 * zb * zb, 0) + (sr + n * 0.4):Lerp(cel.Position, u)
	end
	-- przy każdym uderzeniu kwadrat z kostek rozchodzi się od znaku zapytania albo od gwiazdy
	local od, gdzie, moc = o.PYTAJ, cf * GWIAZDA, 1
	for i = 0, 2 do if e >= o.PYTAJ + i * o.PYT_CO then od, gdzie = o.PYTAJ + i * o.PYT_CO, ekran * V3((i - 1) * 3.3, 0, 0) end end
	if e >= o.ZNIKA + 0.30 then od, gdzie = o.ZNIKA + 0.30, cf * GWIAZDA end
	for i = 0, 3 do
		local x = o.ZNAK_OD + i * o.ZNAK_CO + o.LOT
		if e >= x then od, gdzie, moc = x, cf * GWIAZDA, 1.5 + 0.35 * i end
	end
	local x = (e - od) / 0.44
	if x < 1 then
		for i = 1, W_RAMCE do
			self:_kostka(OD_RAMKI2 + i, (ekran.Rotation + gdzie) * CF(obwod((i - 0.5) / W_RAMCE * 4) * (1.3 + 2.0 * moc * wyjscie(x)) - V3(0, 0, 0.5)), 0.30 * moc ^ 0.5 * (1 - x) ^ 0.7, if i % 2 == 0 then zl else jz)
		end
	end
	if e > o.ZNIKA + 0.25 and e <= o.ZNAK_OD then -- kropka tuszu, zanim ołówek zacznie pisać
		local ile = clamp((e - o.ZNAK_OD - o.LOT) / o.ZNAK_CO + 1, 0, 4)
		local b = (0.34 + 0.09 * ile) * (1 + 0.35 * exp(-7 * (e - od))) * (1 - 0.65 * ci)
		self:_kostka(PUNKT, CF((cf * GWIAZDA):Lerp(sr + n * 0.5, ci * ci)) * ekran.Rotation * KAT(0.6, 0, 1.4 * e), b, jz)
	end
end

---- FINAL CHAPTER: kreski skupienia jak w mandze, na kartce za kotkiem, od brzegów do środka; przy każdym uderzeniu wbijają się głębiej, w ciszy uciekają
function E:_kreski(s, e, o, ci, od, ile, sila)
	local uderz = 0
	for i = 0, 2 do local x = e - o.PYTAJ - i * o.PYT_CO if x > 0 then uderz = max(uderz, 0.7 * exp(-5 * x)) end end
	for i = 0, 3 do local x = e - o.ZNAK_OD - i * o.ZNAK_CO - o.LOT if x > 0 then uderz = max(uderz, (0.8 + 0.12 * i) * exp(-5 * x)) end end
	local z = sila * (1 - ci) ^ 2
	if z < 0.02 then return end
	for i = 1, ile do
		local a = TAU * (i - 0.5 + 0.7 * (los(i, od + 71) - 0.5)) / ile + 0.02 * sin(0.9 * e + i)
		local r0 = mix(34, 9.6 + 5.0 * los(i, od + 72) + 0.4 * sin(1.3 * e + 6 * los(i, od + 73)) - 1.9 * uderz, z)
		local gr = (if od == 0 then 0.16 else 0.26) + 0.40 * los(i, od + 74) ^ 2
		local dl = 24
		self:_plytka(od + i, s.cf * CF(0, 10, PAPIER_Z + 0.32) * KAT(0, 0, a) * CF(0, r0 + dl / 2, 0), V3(gr, dl, 0.05), if i % 3 == 0 then TUSZ2 else TUSZ)
	end
end
---- FINAL CHAPTER: biała kartka zsuwa się z obu stron i zakrywa niebo, a przy wybuchu rozdziera się wzdłuż ząbkowanej szpary
function E:_papier(s, q, wyb, zam)
	local t = if wyb > 0 then s:zamarcie(wyb) else 0
	local stan = if zam > 0 or wyb > 0.83 then -1 elseif t > 0 then t elseif q > 1 then -2 else -10 - q
	if stan == self.papStan then return end
	self.papStan = stan
	for i = 1, 2 * PAPIERU do
		local w, str = (i - 1) // 2, if i % 2 == 0 then 1 else -1
		if stan == -1 or q <= 0 then self.papCf[i] = DALEKO continue end
		local ciecie = 1.35 * (w - 3) + (if w % 2 == 0 then 1.1 else -1.1) + 0.9 * (los(w, 81) - 0.5)
		local u = wyjscie(clamp((q - 0.04 - 0.045 * w) / 0.50, 0, 1), 3)
		local x = ciecie + str * (20 + 42 * (1 - u))
		local y = -2 + PAPIER_WYS * w
		local r = 0
		if t > 0 then
			local v = 0.85 + 0.4 * los(i, 82)
			x += str * (0.9 * min(1, 14 * t) + 62 * v * t ^ 1.7)
			y += 2.5 * v * t - 13 * v * t * t
			r = str * (0.10 + 0.5 * los(i, 83)) * t ^ 1.3 * (if w > 3 then -1 else 1)
		end
		self.papCf[i] = s.cf * CF(x, y, PAPIER_Z + (if t > 0 then 0.5 * (i % 3) * min(1, 6 * t) else 0)) * KAT(0, 0, r)
	end
	workspace:BulkMoveTo(self.papier, self.papCf, Enum.BulkMoveMode.FireCFrameChanged)
end
---- FINAL CHAPTER: czerwona wstążka ze złotym brzegiem spływa z góry łukami, dotyka stron i zostaje między nimi jako zakładka
local TOR_W = { V3(9, 21, -9), V3(6.4, 16, -8), V3(-1, 12.6, -5.2), V3(-6.0, 10.4, -6.6), V3(-3.4, 7.6, -6.4), V3(0.7, 6.7, -5.4) }
local function krzywa(P, x) -- gładko przez punkty
	local n = #P
	local i = clamp(floor(x), 1, n - 1)
	local u = x - i
	local a, b, c, d = P[max(1, i - 1)], P[i], P[i + 1], P[min(n, i + 2)]
	return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * (u * u) + (3 * b - a - 3 * c + d) * (u * u * u))
end
function E:_wstazka(s, e, od)
	local o = s.os
	local t0, t1 = o.GODLO + 0.35, o.BANER + 0.25
	if e < t0 then return end
	local g = s.gdzie -- książka teraz
	local P = table.clone(TOR_W)
	for _, k in { { 1.32, 0.34 }, { 0.1, 0.22 }, { -1.15, 0.24 }, { -1.75, 0.10 } } do table.insert(P, g + WGORE * k[1] + NORM * k[2]) end
	local n = #P
	local x = clamp((e - t0) / (t1 - t0), 0, 1)
	local glowa = 1 + (n - 1) * (1 - (1 - x) ^ 1.7)
	local gz = 1 - x
	local punkt, SEG = glowa, 7
	local przed = krzywa(P, glowa)
	for j = 0, SEG do
		local skala = mix(1, 0.27, gladko(5.2, 7.6, punkt)) -- przy książce jest wielkości zakładki
		local dl = 1.75 * skala
		local dalej = punkt -- cofa się po torze o długość kawałka
		local a = przed
		for _ = 1, 24 do
			if dalej <= 1 then break end
			dalej = max(1, dalej - 0.05)
			a = krzywa(P, dalej)
			if (a - przed).Magnitude >= dl then break end
		end
		if (a - przed).Magnitude < 0.05 then break end
		local w = s.cf * a
		local v = s.cf * przed
		local os_ = (v - w).Unit -- wzdłuż wstążki
		local ku = (if s.kamP then s.kamP - v else s.cf.ZVector)
		local naKsiazce = gladko(6.6, 7.4, punkt)
		ku = ku.Unit:Lerp(s.cf:VectorToWorldSpace(NORM), naKsiazce)
		local bok = os_:Cross(ku).Unit
		local fala = (0.55 * gz + 0.10) * (1 - naKsiazce) * sin(5 * e - 1.1 * j)
		local cf = CFrame.fromMatrix((v + w) / 2, bok, os_, bok:Cross(os_)) * KAT(0, fala, 0)
		local szer = 2.15 * skala
		if j == 0 then -- rozcięty koniec
			for k = 0, 1 do self:_plytka(od + 15 + k, cf * CF((k - 0.5) * 0.62 * szer, -0.06 * dl, 0), V3(0.34 * szer, 0.9 * dl, 0.10 * skala), if k == 0 then L.E(RGB(226, 30, 44)) else L.E(RGB(190, 20, 38))) end
		else
			self:_plytka(od + 2 * j - 1, cf, V3(szer, dl * 1.06, 0.07 * skala), self.zloto)
			self:_plytka(od + 2 * j, cf, V3(0.74 * szer, dl * 1.08, 0.15 * skala), if j % 2 == 0 then L.E(RGB(226, 30, 44)) else L.E(RGB(206, 24, 40)))
		end
		punkt, przed = dalej, a
	end
end

---- INFINITE DREAM
local KSIEZYC, PIKS = V3(0, 9.45, -11.5), 0.62 -- środek księżyca-kota i bok jego piksela
local TARCZA = { 6, 10, 12, 14, 14, 14, 14, 14, 14, 14, 13, 11 } -- szerokości rzędów, od dołu
local K_TON = { RGB(150, 128, 214), RGB(176, 154, 230), RGB(200, 182, 242), RGB(222, 208, 250) }
local STOPNIE = { RGB(236, 226, 250), RGB(190, 172, 236), RGB(255, 226, 150), RGB(150, 130, 222) }
local G_BARWY = { RGB(255, 220, 130), RGB(236, 228, 255), RGB(170, 150, 250) }
local CIEMNE, IRYS, IRYS2 = RGB(26, 16, 66), RGB(255, 168, 16), RGB(255, 200, 48)
-- schody bez końca: przechylona pętla dookoła punktu; z przodu przechodzą niżej, z tyłu wyżej
local function schodek(cf, sr, R, a, nizej) -- nizej: o ile (w promieniach) opada przód
	local p = V3(R * cos(a), 0.24 * R * cos(a) - nizej * R * sin(a), 0.62 * R * sin(a))
	return (cf.Rotation * KAT(0, pi / 2 - a, 0)) + cf * (sr + p)
end
function E:_sen(s, e, o, ci)
	local cf = s.cf
	local g = s.gdzie
	local sr, n, wg, prawo = cf * g, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n)
	local q, w = e - o.ROZPAD, e - o.WSTECZ
	local nurek = gladko(o.STAJE + 0.26, o.WYBUCH - 0.02, e) ^ 2 -- na końcu wszystko wpada do książki

	-- gwiazdy zapalają się po kolei; stoją i oddychają
	for i = 1, 14 do
		local z = gladko(0.10 + 0.06 * i, 0.50 + 0.06 * i, q) * (1 - nurek)
		local x = (if i % 2 == 0 then 1 else -1) * (4.8 + 9.5 * los(i, 91))
		local b = (0.34 + 0.40 * los(i, 93)) * (0.75 + 0.25 * sin((1.2 + los(i, 94)) * e + i)) * z
		self:_kostka(OD_RAMKI + 2 + i, cf * CF(x, 3.5 + 13.5 * ((i * 0.618) % 1), -14), b, G_BARWY[i % 3 + 1])
	end

	-- strony wyfruwają z książki, po dwie z każdą kartką, i stają się schodami; do tej chwili te same kostki to rozsypane godło, które odpływa w górę jak puch
	local sk = 0
	local tk = e - o.WSTECZ_K - 0.05
	if tk > 0 then sk = (1 - exp(-6 * tk) * cos(7 * tk)) * (1 - nurek) end
	local wzejdzie = wyjscie(clamp(tk / 0.75, 0, 1), 3)
	local M = V3(0, 4.5, -11.5):Lerp(KSIEZYC, wzejdzie) + V3(0, 0.16 * sin(1.6 * e), 0)
	M = M:Lerp(g, nurek)
	for k = 1, 2 * PAR do
		local T = o.KARTKI[(k + 1) // 2]
		local u = (e - T[1] - 0.12) / 1.05
		if u <= 0 then
			local v = q / (0.9 + 0.5 * los(k, 1))
			if v < 1 and self.rozP then
				local a = TAU * (k * 0.618 % 1)
				local p = self.rozP + prawo * ((0.4 + 2.2 * los(k, 2)) * cos(a) * wyjscie(v, 2) + 0.35 * sin(4 * v + k)) + V3(0, 0.8 * sin(a) + 5.0 * v * v, 0)
				local S = self.barwyZ or self.tony
				self:_kostka(k, CF(p) * KAT(2 * v + k, 2 * v, 0), (0.22 + 0.18 * los(k, 5)) * (1 - v) ^ 0.6, S[k % #S + 1])
			end
			continue
		end
		u = min(1, u)
		local z = gladko(0, 1, u)
		local cel = schodek(cf, M, 6.6 * (1 - 0.94 * nurek), TAU * k / (2 * PAR) + 0.42 * e + 5 * nurek, 0.46)
		local start = plasko * CF((if k % 2 == 0 then 1 else -1) * 0.9, 0, 0.3) * KAT(pi / 2, 0, 0)
		local a = 2.6 * z + k
		local luk = sin(pi * z)
		local pc = start:Lerp(cel, z) + prawo * (1.9 * cos(a) * luk) + V3(0, 1.2 * luk, 0) + n * (0.7 * sin(a) * luk)
		self:_plytka(k, pc * KAT(3.5 * pi * (1 - z) * (if u < 1 then 1 else 0), 0, 0), V3(1.25, 0.07, 1.6):Lerp(V3(1.02, 0.34, 1.30), z) * (min(1, 6 * u) * (1 - 0.85 * nurek)), if z < 0.6 then KREM else STOPNIE[k % 4 + 1])
	end

	-- światło z książki, dopóki strony lecą
	local sw = gladko(0, 1.0, w) * (1 - gladko(o.WSTECZ_K - 0.25, o.WSTECZ_K, e))
	if tk <= 0 then
		for i = 1, SNOPOW do
			local bok = (i - (SNOPOW + 1) / 2) * 0.45
			for j = 1, W_SNOPIE do
				local y = (j + 1.1 * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
				self:_kostka(OD_SNOPOW + (i - 1) * W_SNOPIE + j, plasko * CF(bok * (1 + 1.1 * y), 0.35 * sin(i * 2.4), 3.6 * y), 0.32 * sw * min(1, 6 * y) * (1 - y) ^ 0.6, G_BARWY[(i + j) % 3 + 1])
			end
		end
		for i = 1, W_RAMCE do
			local p = obwod((i / W_RAMCE * 4 - 0.3 * q) % 4) * V3(2.65, 2.0, 0)
			self:_kostka(OD_RAMKI2 + i, plasko * CF(p + V3(0, 0, 0.22 + 0.1 * sin(3 * e + i))), 0.17 * sw * (1 + 0.3 * sin(4 * e + 2 * i)), G_BARWY[i % 3 + 1])
		end
	end

	-- KSIĘŻYC-KOT: śpi, chrapie „Zzz”, a z każdym znakiem nazwy uchyla złote oko
	if sk > 0.03 then
		local ku = if s.kamP then s.kamP - cf * M else n
		local gz = (ku * V3(1, 0.5, 1)).Unit
		local gx = Y:Cross(gz).Unit
		local oddech = 1 + 0.018 * sin(2.6 * e)
		local E0 = CFrame.fromMatrix(cf * M, gx, gz:Cross(gx), gz) * KAT(0, 0, 0.05 * sin(1.1 * e))
		local ps = PIKS * sk
		local nr = 0
		local function rzad(x, y, z, sz, wy, kol) -- miary w pikselach
			nr += 1
			local i = if nr <= 20 then OD_SNOPOW + nr elseif nr <= 36 then OD_RAMKI2 + nr - 20 elseif nr == 37 then PUNKT else OD_RAMKI + nr - 37
			if sz > 0.05 and wy > 0.05 then self:_plytka(i, E0 * CF(x * ps * oddech, y * ps, z * ps), V3(sz * ps * oddech, wy * ps, 0.35 * ps), kol) end
		end
		for i, sz in TARCZA do rzad(0, i - 6.5, 0, sz, 1.02, K_TON[clamp((i + 2) // 3, 1, 4)]) end
		for str = -1, 1, 2 do
			rzad(str * 4.4, 6.5, -0.1, 4.4, 1.02, K_TON[4])
			rzad(str * 4.9, 7.5, -0.1, 3.2, 1.02, K_TON[4])
			rzad(str * 5.4, 8.6, -0.1, 1.9, 1.2, K_TON[3])
		end
		rzad(0, -1.5, 0.3, 1.8, 1.0, RGB(255, 130, 168))
		local function zamkniete(x, y) -- ‿
			rzad(x - 1.7, y + 0.5, 0.3, 1, 1, CIEMNE)
			rzad(x, y - 0.5, 0.3, 2.4, 1, CIEMNE)
			rzad(x + 1.7, y + 0.5, 0.3, 1, 1, CIEMNE)
		end
		zamkniete(-3.4, 0.4)
		local op = 0
		for i = 1, 4 do
			local x = e - (o.ZNAK_OD + (i - 1) * o.ZNAK_CO + o.LOT)
			if x > 0 then op += ({ 0.24, 0.22, 0.24, 0.34 })[i] * (1 - exp(-11 * x) * cos(16 * x)) end
		end
		local OX, OY = 3.1, 1.0
		if op < 0.04 then zamkniete(OX + 0.2, 0.4)
		else
			local hh = 3.3 * op
			local function pol(y) return 3.0 * max(0, 1 - (abs(y) / (hh + 1.0)) ^ 2) ^ 0.55 end
			for i = 1, 8 do
				local y = i - 4.5
				local wy = clamp(hh + 1.0 - abs(y) + 0.5, 0, 1)
				rzad(OX, OY + y, 0.3, if wy > 0 then 2 * pol(y * 0.96) else 0, wy, CIEMNE)
			end
			for i = 1, 6 do
				local y = i - 3.5
				local wy = clamp(hh - abs(y) + 0.5, 0, 1)
				rzad(OX, OY + y, 0.5, if wy > 0 then 2 * max(0, pol(y) - 0.9) else 0, wy, if i > 3 then IRYS2 else IRYS)
			end
			local sx, sy = 0.35 * sin(1.3 * e) * (1 - gladko(o.STAJE - 0.3, o.STAJE, e)), -0.25
			local duza = 1 + 0.30 * gladko(o.STAJE - 0.12, o.STAJE + 0.1, e) -- wreszcie widzi kotka
			rzad(OX + sx, OY + sy, 0.7, 0.8 * duza, min(4.6, max(0, 2 * hh - 1.2)), CIEMNE)
			rzad(OX + sx, OY + sy, 0.72, 1.4 * duza, min(2.8, max(0, 2 * hh - 2.4)), CIEMNE)
			rzad(OX + sx + 0.9, OY + 1.2, 0.9, 0.9, clamp(hh - 1.5, 0, 0.9), BIEL)
		end
	end

	-- „Zzz” wylatują po jednym, każde wyżej i większe, a potem pękają
	local ku = if s.kamP then s.kamP - cf * M else n
	local gz = (ku * V3(1, 0.5, 1)).Unit
	local gx = Y:Cross(gz).Unit
	local ekran = CFrame.fromMatrix(cf * M, gx, gz:Cross(gx), gz)
	for i, m in self.pyt or {} do
		local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
		local zn = clamp((e - o.ZNIKA - 0.06 * (i - 1)) / 0.26, 0, 1)
		if x <= 0 or zn >= 1 then
			if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
			continue
		end
		local u = wyjscie(min(1, x / 0.5), 3)
		local bok = (1.7 + 0.75 * i) * mix(0.15, 1, u) * (1 - exp(-8 * x) * cos(13 * x)) * (1 + 0.35 * sin(pi * min(1, 2 * zn))) * (1 - zn ^ 2)
		m.Size = V3(bok, bok, bok)
		m.CFrame = ekran * CF(mix(2.0, 4.2 + 1.55 * i, u) + 0.16 * sin(2.1 * x + i), mix(-1, -0.7 + 1.45 * i, u) + 0.25 * x, 2.4) * KAT(0, 0.2 * sin(1.7 * x), -0.16 + 0.10 * sin(2 * x + i))
	end
end

---------------------------------------------------------------- trzy starsze sekrety: wspólne pomoce
local function przodem(s, p, spl) -- układ w punkcie p (układ kotka), przodem do kamery
	local sw = s.cf * p
	local ku = if s.kamP then s.kamP - sw else s.cf.ZVector
	local gz = (ku * V3(1, spl or 0.5, 1)).Unit
	local gx = Y:Cross(gz).Unit
	return CFrame.fromMatrix(sw, gx, gz:Cross(gx), gz)
end
local function ustawWzor(m, cf, bok) -- płaskorzeźba jest kwadratem o boku 1
	if not m then return end
	if not cf or bok < 0.04 then
		if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
		return
	end
	m.Size, m.CFrame = V3(bok, bok, bok), cf
end
local function odZnaku(o, e) -- ile znaków już stoi i ile sekund minęło od ostatniego
	local ile, q = 0, 9
	for i = 1, 4 do
		local x = e - o.ZNAK_OD - (i - 1) * o.ZNAK_CO - o.LOT
		if x >= 0 then ile, q = i, x end
	end
	return ile, q
end

---- ABYSS BREAKER: plac zalewa głębia. Z książki lecą bąble, w tle przepływa olbrzymi cień, trzy bąble niosą „?”, a z każdym znakiem nazwy zapala się ćwierć gwiazdozbioru na jego boku.
local WIEL_Z, WIEL_BOK = -18.5, 24
local PIANA, BLEKIT, LAZUR, ZL = L.E(RGB(224, 248, 255)), L.E(RGB(110, 190, 255)), L.E(RGB(48, 112, 236)), L.E(RGB(255, 208, 90))
local SMUGI_W = { RGB(18, 70, 158), RGB(12, 46, 122) }
local GW_W = { { 1, 8.5 }, { 2, -0.5 }, { 8, 3.6 }, { 15, 4.4 }, { 22, 5.8 }, { 20, -4.2 }, { 16.5, -9 }, { 29, 10 }, { 29, -5.2 }, { 33, 9.2 }, { 33.5, 1.5 }, { 38.5, 0.6 } } -- gwiazdy w pikselach rysunku
local GW_L = { { 1, 3, 1 }, { 2, 3, 1 }, { 3, 4, 1 }, { 4, 5, 2 }, { 4, 6, 2 }, { 6, 7, 2 }, { 5, 8, 3 }, { 6, 9, 3 }, { 5, 9, 3 }, { 8, 10, 4 }, { 10, 11, 4 }, { 11, 12, 4 }, { 9, 12, 4 } } -- { od, do, przy którym znaku }
local GW_KIEDY = { 1, 1, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4 }
function E:_otchlan(s, e, o, ci)
	local cf, g = s.cf, s.gdzie
	local q = e - o.ROZPAD
	local nurek = gladko(o.STAJE + 0.02, o.WYBUCH - 0.12, e)

	-- tafla: rząd piany idzie w górę razem z wodą
	local tafla = -2 + 27 * gladko(0, 1.15, q)
	if tafla < 24 then
		for i = 1, W_RAMCE do
			local x = (i - 8.5) * 2.5
			self:_plytka(OD_RAMKI + i, cf * CF(x, tafla + 0.7 * sin(5 * q + 0.9 * i), -15), V3(2.6, 0.55 + 0.35 * sin(7 * q + 2 * i), 0.5), if i % 3 == 0 then BLEKIT else PIANA)
		end
	end
	-- smugi światła z góry kołyszą się powoli
	for i = 1, 6 do
		local w = gladko(0.7 + 0.08 * i, 1.7 + 0.08 * i, q) * (1 - 0.85 * nurek)
		local x = (i - 3.5) * 6.2 + 1.2 * sin(0.5 * e + i)
		self:_plytka(OD_SNOPOW + i, cf * CF(x, 17 - 3 * (i % 2), -21.5 + 0.1 * i) * KAT(0, 0, rad(-17) + 0.03 * sin(0.7 * e + 2 * i)), V3((1.1 + 1.5 * los(i, 31)) * w, 19 + 5 * los(i, 32), 0.2), SMUGI_W[i % 2 + 1])
	end

	-- bąble: rozsypane godło tonie, a z książki lecą nowe, coraz gęściej; w ciszy przestają
	local gest = gladko(0.3, 1.6, q)
	for i = 1, 2 * PAR do
		local v = q / (1.0 + 0.5 * los(i, 1))
		if i <= 10 and v < 1 and self.rozP then
			local S = self.barwyZ or self.tony
			local a = TAU * (i * 0.618 % 1)
			self:_kostka(i, CF(self.rozP + cf.XVector * (2.6 * cos(a) * wyjscie(v, 2) + 0.4 * sin(5 * v + i)) + V3(0, 1.2 * sin(a) * v - 5 * v * v, 0)) * KAT(v + i, 2 * v, 0), (0.24 + 0.18 * los(i, 5)) * (1 - v) ^ 0.5, S[i % #S + 1])
			continue
		end
		local ZYCIE = 2.2 + 1.3 * los(i, 2)
		local c = (q + 4 * los(i, 3)) / ZYCIE
		local h, k = c % 1, c // 1 * 31 + i
		if q - h * ZYCIE < 0.2 or i > 8 + 20 * gest then continue end
		local zKs = i % 2 == 0 -- co drugi z książki, reszta z całej głębi
		local p0 = if zKs then g + V3((los(k, 4) - 0.5) * 2.4, 0.4, 0) else V3((los(k, 4) - 0.5) * 30, -1, -8 - 9 * los(k, 5))
		local b = (if zKs then 0.20 + 0.26 * los(k, 6) else 0.30 + 0.42 * los(k, 6)) * min(1, 8 * h, 6 * (1 - h)) * (1 - nurek)
		local p = p0 + V3((if zKs then 2.6 * (los(k, 7) - 0.5) * h else 0) + 0.45 * sin(3.4 * q + k), 14 * h ^ 1.15, if zKs then -5 * h else 0)
		if s.kamP then b *= gladko(2.5, 5, (cf * p - s.kamP).Magnitude) end
		self:_kostka(i, cf * CF(p), b, if k % 4 == 0 then PIANA elseif k % 3 == 0 then LAZUR else BLEKIT)
	end

	-- CIEŃ: raz przepływa przez cały kadr, potem wraca i zostaje; w ciszy daje nura
	local x1 = (e - o.WSTECZ + 0.1) / (o.WSTECZ_K - o.WSTECZ + 0.25)
	local wr = gladko(o.PYTAJ + 0.5, o.ZNAK_OD + 0.1, e)
	local R0
	local function luk(x, y, z) return CF(0, y, 40) * KAT(0, -x / 60, 0) * CF(0, 0, z - 40) end -- ściana za nim jest wygięta, więc płynie po łuku, inaczej chowałby się za jej bokiem
	if x1 > 0 and x1 < 1 then R0 = luk(mix(-40, 40, x1), 9.5 + 1.2 * sin(3 * x1), WIEL_Z - 1.5) * KAT(0, 0, 0.10 * cos(3 * x1))
	elseif wr > 0 then R0 = luk(mix(-40, -3.4, wr) + 5 * nurek, 10.4 + 0.35 * sin(1.3 * e) - 27 * nurek ^ 2, WIEL_Z) * KAT(0, 0, 0.05 * sin(0.9 * e) - 1.0 * nurek) end
	ustawWzor(self.cien, R0 and cf * R0, WIEL_BOK)
	if wr > 0 and self.cien then
		local ile = odZnaku(o, e)
		local function miejsce(j) return V3((GW_W[j][1] - 19.5) / 40, (GW_W[j][2] + 0.5) / 40, 0) * WIEL_BOK + V3(0, 0, 0.9) end
		local function zapal(nr) return if nr > ile then 0 else 1 - exp(-12 * (e - o.ZNAK_OD - (nr - 1) * o.ZNAK_CO - o.LOT)) end
		for j = 1, #GW_W do
			local w = zapal(GW_KIEDY[j])
			local b = (if j == 11 then 1.25 else 0.62 + 0.14 * sin(3 * e + j)) * w * (1 - 0.6 * nurek)
			self:_kostka(OD_RAMKI + j, cf * R0 * CF(miejsce(j)) * KAT(0, 0, pi / 4), b, if j == 11 or j % 3 == 0 then ZL else PIANA)
		end
		for j, l in GW_L do
			local w = zapal(l[3])
			if w < 0.02 then continue end
			local a, b = miejsce(l[1]), miejsce(l[2])
			local d = b - a
			self:_plytka(OD_RAMKI2 + j, cf * R0 * CF(a + d * 0.5 * w) * KAT(0, 0, math.atan2(d.Y, d.X)), V3(d.Magnitude * w, 0.17, 0.12), BLEKIT)
		end
	end

	-- trzy bąble z „?”: wychodzą z książki, rosną, chwieją się i pękają na drobne
	for i, m in self.pyt or {} do
		local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
		local pk = e - o.ZNIKA - 0.07 * (i - 1)
		if x <= 0 or pk > 0.10 then ustawWzor(m) else
			local u = wyjscie(min(1, x / 0.75), 3)
			local p = (g + V3(0, 0.6, 0)):Lerp(V3((i - 2) * 4.5, 8.6 + (if i == 2 then 1.5 else 0), -4.8), u) + V3(0.18 * sin(2.6 * x + i), 0.25 * sin(1.9 * x + 2 * i), 0)
			local bok = 4.2 * mix(0.15, 1, u) * (1 + 0.07 * sin(9 * x) * exp(-1.6 * x)) * (1 + 2.4 * max(0, pk))
			ustawWzor(m, przodem(s, p, 0.62) * KAT(0, 0, 0.09 * sin(2.2 * x + i)), bok)
		end
		if pk > 0 and pk < 0.5 then
			local y = pk / 0.5
			for j = 1, 4 do
				local a = TAU * j / 4 + i
				self:_kostka(OD_SNOPOW + 6 + (i - 1) * 4 + j, przodem(s, V3((i - 2) * 4.5, 8.6 + (if i == 2 then 1.5 else 0), -4.8), 0.62) * CF((2.0 + 1.6 * y) * cos(a), (2.0 + 1.6 * y) * sin(a) + 1.4 * y, 0), 0.42 * (1 - y) ^ 0.7, if j % 2 == 0 then PIANA else BLEKIT)
			end
		end
	end
end
function E:_otchlanFinal(s, e, o, wyb, tw, fin, g, gb, srG, ekran)
	local cf = s.cf
	-- wieloryb wyskakuje z głębi, przelatuje łukiem za godłem i znika pod taflą
	local u = wyb / 1.25
	if u < 1 then
		local x, y = mix(-15, 17, u), -11 + 26 * sin(pi * min(1, u * 0.98)) ^ 0.85
		ustawWzor(self.wiel, cf * CF(x, y, -16) * KAT(0, 0, mix(1.05, -1.05, gladko(0.08, 0.95, u))), 25)
	else ustawWzor(self.wiel) end
	ustawWzor(self.cien)
	-- dwa rozpryski: tam, gdzie przebija taflę, i tam, gdzie do niej wraca
	for nr, R in { { -9.5, 0, 0, 28 }, { 13.5, 1.02, 28, W_RAMCE } } do
		local t0 = wyb - R[2]
		if t0 <= 0 or t0 > 1.5 then continue end
		for i = 1, R[4] do
			local k = i + 40 * nr
			local t = max(0, t0 - 0.16 * los(k, 42))
			local y = (12 + 13 * los(k, 41)) * t - 17 * t * t
			if y < -2 then continue end
			local a = (i * 0.618 % 1 - 0.5) * 2
			self:_kostka(if nr == 1 then i else OD_RAMKI + i, cf * CF(R[1] + a * (1.4 + 10 * t * (0.5 + los(k, 43))), 0.8 + y, -14 + 5 * los(k, 44)) * KAT(3 * t + i, 2 * t, 0), (0.45 + 0.85 * los(k, 45)) * min(1, 12 * t), if i % 7 == 0 then ZL elseif i % 2 == 0 then PIANA else BLEKIT)
		end
	end
	if g > 1.0 then self:_ruch(s, e, gladko(1.0, 1.8, g)) end
	if g < 0 or gb < 0.2 then return end
	-- godło wstaje z morza: po bokach dwa grzebienie zawijają się nad nim, z przodu faluje tafla z pianą
	local wst = wyjscie(min(1, g / 0.5), 3)
	local bije = if fin > 0 then 0.10 * exp(-2.4 * fin) * cos(7 * fin) else 0
	for i, m in self.grzbiety or {} do
		local str = if i == 1 then -1 else 1
		ustawWzor(m, ekran * CF(str * gb * (0.70 + 0.02 * sin(1.3 * g)), gb * (-0.20 - 0.8 * (1 - wst) + 0.025 * sin(2 * g + 2 * i)), 0.08 * gb) * KAT(0, 0, -str * (0.05 * sin(1.6 * g + i) + bije)), 0.90 * gb * (0.4 + 0.6 * wst) * (1 + bije))
	end
	for p = 1, 10 do
		local x = (p - 5.5) * 0.225 * gb
		local h = gb * (0.15 + 0.035 * sin(3.2 * g + 1.3 * p) + 0.6 * bije) * wst
		self:_plytka(OD_SNOPOW + 2 * p - 1, ekran * CF(x, -0.62 * gb + h / 2, 0.15 * gb), V3(0.23 * gb, h, 0.05 * gb), if p % 2 == 0 then BLEKIT else LAZUR)
		self:_plytka(OD_SNOPOW + 2 * p, ekran * CF(x, -0.62 * gb + h, 0.16 * gb), V3(0.23 * gb, 0.045 * gb * wst, 0.06 * gb), PIANA)
	end
	if g > 1.75 then -- z grzebieni pryskają krople
		for i = 1, W_RAMCE do
			local str = if i % 2 == 0 then 1 else -1
			local h = (g / (0.95 + 0.4 * los(i, 46)) + los(i, 47)) % 1
			self:_kostka(OD_RAMKI + i, ekran * CF(str * gb * (0.95 - 0.10 * los(i, 48) - 0.62 * h), gb * (0.10 + 0.20 * los(i, 49) + 0.75 * h - 1.25 * h * h), 0.10 * gb), gb * 0.05 * min(1, 5 * h, 5 * (1 - h)) * gladko(1.75, 2.2, g), if i % 4 == 0 then ZL elseif i % 3 == 0 then BLEKIT else PIANA)
		end
	end
end

---- SILENT LOTUS: czarne lustro wody. Prawie nic się nie rusza: opada jeden czerwony płatek, trzy krople robią kręgi, z wody wynurza się pąk. Odbicie to te same rzeczy, odwrócone i ciemniejsze, bo czerni pod wodą nie widać.
local WODA, KWIAT_Z = 5.4, -12
local KWIAT_B, KWIAT_D = 1.28, 0.56 -- długość płatka i jak nisko pod środkiem godła jest dno kwiatu, w bokach godła
local PL_B, PL_C, CZERW, CZERW_C = L.E(RGB(250, 246, 240)), RGB(66, 62, 78), L.E(RGB(226, 30, 46)), RGB(78, 10, 22)
local KRAG_K = { RGB(226, 222, 230), RGB(150, 146, 160), RGB(84, 80, 94) }
-- krąg na wodzie z płytek; r: promień, w: grubość 0–1
function E:_krag(od, ile, cfM, r, w, splaszcz)
	if w < 0.03 or r < 0.05 then return end
	local k = KRAG_K[if w > 0.62 then 1 elseif w > 0.30 then 2 else 3]
	for i = 1, ile do
		local a = TAU * (i - 0.5) / ile
		if splaszcz then -- w płaszczyźnie ekranu
			local p, d = V3(r * cos(a), splaszcz * r * sin(a), 0), V3(-sin(a), splaszcz * cos(a), 0)
			self:_plytka(od + i, cfM * CF(p) * KAT(0, 0, math.atan2(d.Y, d.X)), V3(r * TAU / ile * d.Magnitude * 0.86, 0.02 * r + 0.06 * w, 0.05), k)
		else
			self:_plytka(od + i, cfM * CF(r * cos(a), 0, r * sin(a)) * KAT(0, pi / 2 - a, 0), V3(r * TAU / ile * 0.88, 0.10, 0.12 + 0.34 * w), k)
		end
	end
end
-- KWIAT z płaskich płatków, przodem do kamery, jak na banerze. cfB: środek dna kwiatu, b: długość największego płatka, otw: 0 pąk – 1 rozkwit (każda warstwa osobno), odb: jak mocno widać odbicie
local PLATKI = { -- tylko tylne mają odbicie
	-- warstwa (3 z tyłu), kąt, długość i szerokość po rozkwicie; kąt, długość, przesunięcie w bok i szerokość w pąku
	{ 3, 0, 1.00, 1.00, 0, 1.00, 0, 1.1 }, { 3, -31, 1.00, 1.00, 5, 0.97, -0.09, 1.1 }, { 3, 31, 1.00, 1.00, -5, 0.97, 0.09, 1.1 }, { 3, -59, 1.00, 1.05, 9, 0.90, -0.16, 1.1 }, { 3, 59, 1.00, 1.05, -9, 0.90, 0.16, 1.1 }, { 3, -84, 1.08, 1.05, 13, 0.76, -0.20, 1.1 }, { 3, 84, 1.08, 1.05, -13, 0.76, 0.20, 1.1 },
	{ 2, -15, 0.80, 1.15, 4, 0.86, -0.07, 1.1 }, { 2, 15, 0.80, 1.15, -4, 0.86, 0.07, 1.1 }, { 2, -45, 0.82, 1.15, 10, 0.66, -0.15, 1.1 }, { 2, 45, 0.82, 1.15, -10, 0.66, 0.15, 1.1 },
	{ 1, -70, 0.72, 1.25, 6, 0.50, -0.08, 1.2 }, { 1, 70, 0.72, 1.25, -6, 0.50, 0.08, 1.2 }, { 1, 0, 0.34, 2.10, 0, 0.62, 0, 1.3 },
}
function E:_kwiat(cfB, b, otw, odb, e)
	local ktory = { 0, 0, 0 }
	for i, p in PLATKI do
		local w = p[1]
		ktory[w] += 1
		local m = (self["platki" .. w] or {})[ktory[w]]
		local c = if w == 3 then (self.platki4 or {})[ktory[w]] else nil
		if b < 0.1 then
			ustawWzor(m)
			ustawWzor(c)
			continue
		end
		local x = otw[w]
		local kat = rad(mix(p[5], p[2], x)) + 0.012 * sin(1.3 * e + i) * x
		local dl, sz, bok = b * mix(p[6], p[3], x), mix(p[8], p[4], x), b * p[7] * (1 - x) -- w pąku czubki schodzą się u góry
		local z = ((if w == 1 then 0.17 elseif w == 2 then -0.05 else -0.11) + 0.004 * i) * b
		if m then m.Size, m.CFrame = V3(dl * sz, dl, dl), cfB * CF(bok, if i == #PLATKI then -0.05 * b else 0, z) * KAT(0, 0, -kat) * CF(0, dl * 0.5, 0) end
		if c then
			local d = dl * 0.60 * odb
			if d < 0.05 * b then ustawWzor(c) else c.Size, c.CFrame = V3(dl * sz, d, dl), cfB * CF(bok, -0.02 * b, z - 0.06 * b) * KAT(0, 0, pi + 0.9 * kat) * CF(0, d * 0.5, 0) end
		end
	end
end
local PLATEK = V3(0.62, 0.09, 0.95)
local function naWodzie(i) -- → gdzie płatek kładzie się na wodzie, jak jest duży; pierwszy jest czerwony i leży najbliżej
	if i == 1 then return V3(-2.6, WODA, -8.2), 1.5 end
	return V3((if i % 2 == 0 then 1 else -1) * (4.2 + 8.5 * los(i, 2)), WODA, -8 - 11 * los(i, 3)), 0.8 + 0.6 * los(i, 6)
end
function E:_lotos(s, e, o, ci)
	local cf = s.cf
	local q = e - o.ROZPAD

	-- płatki: rozsypane godło opada na wodę i zostaje; pierwszy jest czerwony, spada najwolniej i dotyka wody dokładnie wtedy, gdy zapada cisza
	local stoi = e - clamp(e - o.ZNIKA, 0, 0.44) -- gdy trzy kręgi wracają do środka, płatki na wodzie zamierają
	for i = 1, PAR do
		local jeden = i == 1
		local od, dl = if jeden then 0.45 else 0.02 * i, if jeden then o.WSTECZ_K - o.ROZPAD - 0.45 else 1.5 + 0.9 * los(i, 1)
		local v = clamp((q - od) / dl, 0, 1)
		if q < od then continue end
		local cel, duzy = naWodzie(i)
		local skad = if jeden then V3(-0.5, 15.5, -8.2) else V3(cel.X * 0.55, 9.6 + 3 * los(i, 5), -6)
		local wah = sin((if jeden then 3.0 else 3.6) * (q - od) + 6 * los(i, 4)) * (1 - v) ^ 0.4
		local p = skad:Lerp(cel, if jeden then v else 1 - (1 - v) ^ 1.5) + V3((if jeden then 2.0 else 1.1) * wah, 0, 0)
		if v >= 1 then p += V3(0.10 * sin(0.7 * stoi + i), 0, 0.08 * sin(0.5 * stoi + 2 * i)) end
		local h = p.Y - WODA
		local roz = PLATEK * (duzy * min(1, 5 * (q - od)))
		local skret = KAT(0.75 * wah + 0.5 * min(1, h), i * 1.3 + 0.8 * (1 - v), 0.8 * wah)
		self:_plytka(2 * i - 1, cf * CF(p) * skret, roz, if jeden then CZERW else PL_B)
		if h < 5 then self:_plytka(2 * i, cf * CF(p.X, WODA - 0.12 - 0.8 * h, p.Z + 0.1) * KAT(-0.75 * wah, i * 1.3, -0.8 * wah), roz * 0.92, if jeden then CZERW_C else PL_C) end
	end
	local function krag(od, ile, p, t, dor, gas) -- krąg od dotknięcia: szybko, potem coraz wolniej
		if t <= 0 then return end
		self:_krag(od, ile, cf * CF(p), dor * (1 - exp(-1.5 * t)) * (1 - gas), (0.95 * exp(-0.75 * t) + 0.05) * (1 - gas ^ 3))
	end
	local ile, qz = odZnaku(o, e)
	if e < o.PYTAJ + 2 * o.PYT_CO then krag(OD_SNOPOW, 20, V3(-2.6, WODA, -8.2), e - o.WSTECZ_K, 4.2, gladko(0.55, 0.92, e - o.WSTECZ_K)) end

	-- TRZY KROPLE zamiast „???”: spadają po kolei, każda robi krąg; potem kręgi wracają do środka
	local KR = { V3(-5.2, WODA, KWIAT_Z), V3(0, WODA, KWIAT_Z), V3(5.2, WODA, KWIAT_Z) }
	local sch = gladko(0, 0.42, e - o.ZNIKA)
	for i = 1, 3 do
		local t = e - o.PYTAJ - (i - 1) * o.PYT_CO
		local m = self.pyt and self.pyt[i]
		if t > -0.42 and t < 0 then
			local u = (t + 0.42) / 0.42
			ustawWzor(m, przodem(s, KR[i] + V3(0, 9.2 * (1 - u * u) + 0.8, 0), 0.4), 3.0 * min(1, 4 * u))
		else ustawWzor(m) end
		if sch < 1 then krag(({ OD_RAMKI, OD_RAMKI2, OD_SNOPOW })[i], if i == 3 then 20 else 16, KR[i]:Lerp(KR[2], sch), t, 5.0 - 0.4 * i, sch) end
	end

	-- PĄK wynurza się z wody; każdy znak nazwy trochę go rozchyla i puszcza krąg
	local w = wyjscie(clamp((e - o.ZNIKA - 0.22) / 0.60, 0, 1), 3)
	local op = 0.05 * ile + (if ile > 0 then 0.03 * exp(-5 * qz) else 0) - 0.12 * ci
	local M = przodem(s, V3(0, WODA, KWIAT_Z), 0.16)
	self:_kwiat(M, 6.4 * w * (1 + 0.03 * ile), { op * 1.5, op, 0.5 * op }, 1 - 0.4 * ci, e)
	if ile > 0 and sch >= 1 then krag(OD_RAMKI, 16, KR[2], qz + 0.12, 8.5, 0) end
	if ile > 1 and sch >= 1 then krag(OD_RAMKI2, 16, KR[2], qz + 0.12 + o.ZNAK_CO, 8.5, 0) end
end
function E:_lotosFinal(s, e, o, wyb, tw, fin, g, gb, srG, ekran, G)
	local zlozone = min(1, max(0, e - o.BANER) * 5) -- nad książką kwiat jest mały i bez odbicia
	-- rozkwit: warstwa po warstwie, miękko; środek przenosi się znad wody pod godło
	local otw = {}
	for w = 1, 3 do otw[w] = mix(0.18, 1, wyjscie(clamp((wyb - 0.10 * (3 - w)) / 1.15, 0, 1), 3)) + (if fin > 0 then 0.05 * exp(-3 * fin) * sin(8 * fin) else 0) end
	local b = if g > 0.62 then gb * KWIAT_B else mix(7.2, G[2] * KWIAT_B, wyjscie(min(1, wyb / 0.8), 3))
	if s.zo then b *= 1 - gladko(0, 0.3, e - s.zo) end
	local B = if g > 0.62 then ekran * CF(0, -KWIAT_D * gb, -0.02 * gb) else przodem(s, V3(0, WODA, KWIAT_Z):Lerp(G[1] - V3(0, KWIAT_D * G[2], 0), gladko(0, 0.62, wyb)), 1)
	self:_kwiat(B, b, otw, 1 - zlozone, e)
	-- szerokie, coraz cieńsze kręgi rozchodzą się od kwiatu
	for i = 0, 1 do
		local t = (wyb + 1.3 * i) % 2.6
		if wyb + 1.3 * i >= 1.3 * i and (i == 0 or wyb > 1.3) and zlozone < 0.5 then self:_krag(if i == 0 then OD_RAMKI else OD_SNOPOW, if i == 0 then W_RAMCE else 20, B * CF(0, -0.03 * b, 0.22 * b), b * (0.4 + 0.75 * (1 - exp(-1.3 * t))), 0.9 * exp(-1.1 * t) * min(1, 6 * t), 0.16) end
	end
	if g < 0 then -- kwiat się otwiera, a płatki zrywają się z wody
		local x = wyb / (o.GODLO - o.WYBUCH)
		for i = 1, PAR do
			local p, duzy = naWodzie(i)
			self:_plytka(2 * i - 1, s.cf * CF(p + V3(0.3 * p.X * x, 5 * x * x, 0)) * KAT(2.4 * x, i * 1.3 + x, (if i % 2 == 0 then 1.5 else -1.5) * x), PLATEK * (duzy * (1 - x) ^ 0.6), if i == 1 then CZERW else PL_B)
		end
		return
	end
	self:_ruch(s, e, gladko(0, 0.8, g))
end

---- GENESIS PAW: nie ma nic oprócz jednego punktu, który bije jak serce. Dookoła niego powstają trzy orbity, potem światło, woda, ziemia i życie, a wielki wybuch układa się w galaktykę w kształcie łapy.
local PUNKT_G = V3(0, 8.4, -6.5)
local SERCE = { 0.80, 1.50, 2.12 } -- uderzenia od rozpadu
E.SERCE = SERCE
local ZLOTO_G, KREM_G, FIOLET_G, BLEKIT_G, ROZ_G = L.E(RGB(255, 200, 74)), L.E(RGB(255, 240, 196)), L.E(RGB(160, 92, 250)), L.E(RGB(92, 136, 250)), L.E(RGB(240, 120, 200))
local ORBITY = { { 2.5, 0.25, 0.10, ZLOTO_G }, { 3.9, -0.55, 0.42, FIOLET_G }, { 5.3, 0.62, -0.30, BLEKIT_G } } -- promień, przechyły, barwa
local ETAPY = { KREM_G, BLEKIT_G, ZLOTO_G, L.E(RGB(110, 226, 110)) } -- światło, woda, ziemia, życie
function E:_geneza(s, e, o, ci)
	local q = e - o.ROZPAD
	local zap = gladko(o.STAJE + 0.05, o.WYBUCH - 0.10, e) -- na końcu wszystko wraca do punktu
	local PL = przodem(s, PUNKT_G, 0.5)
	local ile, qz = odZnaku(o, e)

	-- rozsypane godło wpada w punkt
	local v = q / 0.62
	if v < 1 and self.rozP then
		local S = self.barwyZ or self.tony
		for i = 1, 2 * PAR do
			local a, u = TAU * (i * 0.618 % 1) + 5 * v * v, v ^ 2.2
			local r = (1.2 + 2.4 * los(i, 2)) * sin(pi * min(1, v + 0.12)) * (1 - u)
			self:_kostka(i, CF(self.rozP:Lerp(PL.Position, u) + PL.XVector * (r * cos(a)) + V3(0, r * sin(a), 0)) * KAT(4 * v + i, 3 * v, 0), (0.24 + 0.16 * los(i, 5)) * (1 - u) ^ 0.6, S[i % #S + 1])
		end
	else -- pył z całej pustki krąży i opada na punkt, coraz szybciej
		local gest = gladko(o.WSTECZ, o.WSTECZ_K, e) * (1 - 0.55 * gladko(o.PYTAJ, o.ZNIKA, e)) * (1 - zap)
		for i = 1, 2 * PAR do
			local ZYCIE = 2.3 - 0.9 * gladko(o.WSTECZ, o.WSTECZ_K, e)
			local h = (q / ZYCIE + los(i, 51)) % 1
			if q - h * ZYCIE < 0.45 or i > 28 * gest then continue end
			local r = 13.5 * (1 - h) ^ 1.3
			local a = TAU * los(i, 52) + 3.6 * h * h + 0.3 * q
			self:_kostka(i, PL * CF(r * cos(a), 0.42 * r * sin(a), -2 * sin(a)), (0.14 + 0.20 * los(i, 53)) * min(1, 6 * h, 9 * (1 - h)), if i % 3 == 0 then FIOLET_G elseif i % 3 == 1 then ZLOTO_G else BLEKIT_G)
		end
	end

	-- PUNKT: bije jak serce (dwa uderzenia), potem rośnie w gwiazdę
	local bije = 0
	for _, t in SERCE do
		local x = q - t
		if x > 0 then bije = max(bije, exp(-9 * x), 0.65 * exp(-9 * abs(x - 0.18))) end
	end
	for i = 0, 2 do local x = e - o.PYTAJ - i * o.PYT_CO if x > 0 then bije = max(bije, 0.8 * exp(-7 * x)) end end
	local zb = gladko(o.ZNIKA, o.ZNIKA + 0.36, e)
	local pb = 0.42 * gladko(0.25, 0.6, q) * (1 + 1.3 * bije) + 0.9 * zb * (if ile > 0 then 0 else 1)
	if ile > 0 then pb = 0.75 * zap end
	self:_kostka(PUNKT, PL * CF(0, 0, 0.5) * KAT(0.6 * e, 0, pi / 4 + 0.5 * e), pb, KREM_G)
	-- z każdym uderzeniem rozchodzi się cienki krąg
	for nr, t in SERCE do
		local x = (q - t) / 0.62
		if x > 0 and x < 1 and e < o.PYTAJ then
			for i = 1, W_RAMCE do
				local a = TAU * i / W_RAMCE
				self:_kostka(OD_RAMKI2 + i, PL * CF((0.8 + 3.4 * wyjscie(x, 2)) * cos(a), (0.8 + 3.4 * wyjscie(x, 2)) * sin(a), 0) * KAT(0, 0, a), 0.20 * (1 - x) ^ 0.8, if nr % 2 == 0 then FIOLET_G else ZLOTO_G)
			end
		end
	end

	-- TRZY ORBITY zamiast „???”, na każdej jedna planeta; potem zapadają się w punkt
	if zb < 1 then
		for i, O in ORBITY do
			local x = e - o.PYTAJ - (i - 1) * o.PYT_CO
			local m = self.pyt and self.pyt[i]
			if x <= 0 then ustawWzor(m) continue end
			local r = O[1] * (1 - exp(-7 * x) * cos(9 * x)) * (1 - zb)
			local K = PL * KAT(1.12 + O[2] * 0.3, 0, 0) * KAT(0, O[2], O[3])
			local od = ({ OD_RAMKI, OD_RAMKI2, OD_SNOPOW })[i]
			for j = 1, 16 do
				local a = TAU * j / 16 + 0.35 * x
				self:_plytka(od + j, K * CF(r * cos(a), r * sin(a), 0) * KAT(0, 0, a), V3(0.10, max(0.04, r * TAU / 16 * 0.62), 0.10), O[4])
			end
			local a = 2.4 * x * (1.2 - 0.16 * i) + 2.1 * i + 4 * zb
			local p = (K * CF(r * cos(a), r * sin(a), 0)).Position
			ustawWzor(m, PL.Rotation + p, (1.05 + 0.30 * i) * min(1, 6 * x) * (1 - 0.8 * zb))
		end
	else for _, m in self.pyt or {} do ustawWzor(m) end end

	-- STWORZENIE: przy każdym znaku glob staje się czymś nowym
	for i, m in self.globy or {} do
		if i ~= ile or zap >= 1 then ustawWzor(m) else
			local bok = (4.6 + 0.55 * i) * (1 - 0.30 * exp(-9 * qz) * cos(17 * qz)) * (1 - zap) ^ 0.8
			ustawWzor(m, PL * CF(0, 0.10 * sin(1.5 * e), 0) * KAT(0, 0.30 * sin(0.9 * e), 0.06 * sin(1.1 * e) + 5 * zap * zap), bok)
		end
	end
	if ile > 0 then
		local x = qz / 0.5
		if x < 1 then -- fala w barwie tego, co powstało
			for i = 1, W_RAMCE do
				local a = TAU * i / W_RAMCE
				local r = 2.4 + 4.6 * wyjscie(x)
				self:_kostka(OD_RAMKI2 + i, PL * CF(r * cos(a), r * sin(a), 0.2) * KAT(0, 0, a), 0.48 * (1 - x) ^ 0.7, ETAPY[ile])
			end
		end
		-- księżyc i pas kamieni od trzeciego znaku; z każdym znakiem przybywa gwiazd
		local pas = if ile >= 3 then gladko(0, 0.6, e - o.ZNAK_OD - 2 * o.ZNAK_CO - o.LOT) * (1 - zap) else 0
		if pas > 0.02 then
			for i = 1, W_RAMCE do
				local a = TAU * (i + 0.5 * los(i, 55)) / W_RAMCE + 0.55 * e
				self:_kostka(OD_RAMKI + i, PL * KAT(1.22, 0.22, 0) * CF(5.0 * pas * cos(a), 5.0 * pas * sin(a), 0), (if i == 1 then 0.60 else 0.20 + 0.18 * los(i, 56)) * pas, if i == 1 then KREM_G elseif i % 3 == 0 then FIOLET_G else ZLOTO_G)
			end
		end
		for i = 1, SNOPOW * W_SNOPIE do
			local nr = (i - 1) % 4 + 1
			local z = gladko(0, 0.35, e - o.ZNAK_OD - (nr - 1) * o.ZNAK_CO - o.LOT)
			if z <= 0 then continue end
			local a, r = TAU * (i * 0.618 % 1), 6.5 + 8 * los(i, 57)
			local cel = V3(1.35 * r * cos(a), 0.80 * r * sin(a), -5)
			self:_kostka(OD_SNOPOW + i, PL * CF(cel * (mix(0.2, 1, z) * (1 - zap ^ 2))) * KAT(0, 0, pi / 4), (0.26 + 0.30 * los(i, 58)) * z * (0.8 + 0.2 * sin(2 * e + i)) * (1 - 0.6 * zap), if i % 3 == 0 then BLEKIT_G elseif i % 3 == 1 then KREM_G else ZLOTO_G)
		end
	end
end
-- galaktyka w kształcie łapy: duża opuszka z godłem w środku i cztery palce, w każdej kręci się mała galaktyka. K: płaszczyzna godła, b: bok godła, z0: jak duża jest opuszka, zp: funkcja albo liczba dla palców
local PALCE = { { -0.60, 0.33 }, { -0.225, 0.66 }, { 0.225, 0.66 }, { 0.60, 0.33 } } -- miejsca palców, w bokach opuszki
local OPUSZKA = 1.80 -- bok opuszki w bokach godła
function E:_lapa(K, b, z0, zp, obr)
	local P = OPUSZKA * b
	if self.poduszka then ustawWzor(self.poduszka, if K then K * CF(0, 0, -0.12 * b) else nil, P * z0) end
	for i, m in self.palce or {} do
		local x = if type(zp) == "number" then zp else zp(i)
		ustawWzor(m, if K then K * CF(PALCE[i][1] * P, PALCE[i][2] * P, -0.10 * b) * KAT(0, 0, (if i % 2 == 0 then 1 else -1) * obr) else nil, 0.42 * P * x)
	end
end
function E:_genezaFinal(s, e, o, wyb, tw, fin, g, gb, srG, ekran, G)
	for _, m in self.globy or {} do ustawWzor(m) end
	local b = if g < 0.62 then G[2] else gb
	local EK = if g < 0.62 then przodem(s, G[1], 0.62) else ekran
	local obr = 0.7 * max(0, g) + (if fin > 0 then 3 * wyjscie(min(1, fin / 1.4), 3) else 0)
	local puls = if fin > 0 then 1 + 0.12 * exp(-3 * fin) * cos(8 * fin) else 1
	local K = EK * KAT(0, 0, 0.08 * sin(1.7 * g) * gladko(0.8, 1.6, g)) -- łapa lekko macha
	-- z wybuchu powstaje najpierw opuszka, potem po kolei odbijają się palce
	self:_lapa(K, b, wyjscie(clamp((tw - 0.30) / 0.45, 0, 1), 3) * puls, function(i)
		local x = wyb - o.GODLO + o.WYBUCH - 0.06 - 0.10 * i
		return if x <= 0 then 0 else (1 - exp(-11 * x) * cos(15 * x)) * puls
	end, obr)
	-- wielki wybuch: kostki lecą na wszystkie strony, a potem składają się w tarczę galaktyki o dwóch ramionach, która obraca się dookoła łapy
	local zloz = gladko(0.38, 1.25, tw)
	local ILE = 2 * PAR + W_RAMCE + SNOPOW * W_SNOPIE
	for i = 1, ILE do
		local a, h = TAU * (i * 0.618 % 1), los(i, 61)
		local wyl = V3(cos(a) * (0.30 + 0.80 * h), sin(a) * (0.30 + 0.80 * h), 0.45 * (los(i, 62) - 0.3)) * (19 * wyjscie(min(1, tw / 0.60), 3))
		local d = (i - 1) // 2 / (ILE / 2) -- 0 przy łapie, 1 na końcu ramienia
		local a2 = (i % 2) * pi + 3.6 * d + 0.45 * obr + 0.45 * (los(i, 64) - 0.5)
		local r = b * (1.32 + 1.55 * d + 0.26 * (los(i, 65) - 0.5))
		local cel = KAT(0, 0, 0.16) * V3(r * cos(a2), 0.23 * r * sin(a2) - 0.10 * b, -0.32 * r * sin(a2)) -- tarcza widziana z boku: za łapą wyżej, przed nią niżej
		local bok = mix((0.45 + 0.75 * los(i, 63)) * min(1, 14 * tw), b * (0.135 - 0.07 * d) * (0.6 + 0.7 * h), zloz)
		local nr = if i <= 2 * PAR then i elseif i <= 2 * PAR + W_RAMCE then OD_RAMKI + i - 2 * PAR else OD_SNOPOW + i - 2 * PAR - W_RAMCE
		self:_kostka(nr, EK * CF(wyl:Lerp(cel, zloz)) * KAT(3 * (1 - zloz) * tw + i * (1 - zloz), 0, a + obr), bok, if d < 0.22 then KREM_G elseif i % 4 == 0 then ROZ_G elseif d < 0.55 then ZLOTO_G elseif i % 3 == 0 then BLEKIT_G else FIOLET_G)
	end
	-- fala uderzeniowa od punktu
	local x = tw / 0.55
	if x < 1 and g < 0.05 then
		for i = 1, W_RAMCE do
			local a = TAU * i / W_RAMCE
			local r = 15 * wyjscie(x, 2)
			self:_kostka(OD_RAMKI2 + i, EK * CF(r * cos(a), r * sin(a), -1) * KAT(0, 0, a), 1.1 * (1 - x) ^ 0.7, if i % 2 == 0 then KREM_G else ZLOTO_G)
		end
	end
end
function E:_zamknijTajne(s, gsw, gb, e) -- przy zamykaniu kwiat, fale i łapa maleją razem z godłem, reszta już zniknęła
	if self.wiel then ustawWzor(self.wiel) end
	local jest = gsw and gb and gb > 0.1
	local K = if jest then CFrame.fromMatrix(gsw, s.cf.XVector, Y, s.cf.ZVector) else nil
	if self.platki3 then self:_kwiat(if K then K * CF(0, -KWIAT_D * gb, 0) else CF(), if K then KWIAT_B * gb else 0, { 1, 1, 1 }, 0, e) end
	for i, m in self.grzbiety or {} do ustawWzor(m, K and K * CF((if i == 1 then -0.70 else 0.70) * gb, -0.20 * gb, 0.08 * gb), 0.90 * (gb or 0)) end
	self:_lapa(K, gb or 0, 1, 1, e)
end

---- AKTY 2 i 3: kostki ze stron składają się w godło, a potem finał tym większy, im rzadszy skill
function E:_final(s, e, wyb, fin, nr, M, S, srG, gb)
	local cf, o = s.cf, s.os
	local sr, n, wg, prawo = cf * KSIAZKA, cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE), cf.XVector
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n)
	local tw = s:zamarcie(wyb) -- wybuch na chwilę staje w powietrzu
	local TG = s:zamarcie(o.GODLO - o.WYBUCH)
	local g = e - o.GODLO
	local tajne = nr == 8
	local ruch = if tajne then (TAJNE[s.w.skill] or TAJNE.geneza).ruch else nil
	local wicher = nr == 6 or nr == 7 -- kartki dalej krążą, tylko szerzej, więc nie zasłaniają godła ani banera
	local od1 = if wicher then KARTEK // 2 + 1 else 1

	-- wyrzucone kostki: na wszystkie strony i ku kamerze, zawisają, po czym zbiegają się w godło
	local wlasny = FINALY[ruch] or (if s.naj and s.naj.finalWlasny then "_najFinal" else nil)
	if g < 0 and not wlasny then
		local x = clamp(tw / TG, 0, 1)
		local x1, x2 = wyjscie(min(1, x / 0.62), 3), clamp((x - 0.60) / 0.40, 0, 1) ^ 2
		for i = 1, 2 * PAR + W_RAMCE do
			local a, b = TAU * (i * 0.618 % 1), los(i, 3)
			local kier = prawo * cos(a) + wg * sin(a) + n * (0.35 + 1.1 * b)
			local p = sr + kier * (0.3 + (1.7 + 0.30 * nr + 1.3 * los(i, 4)) * x1)
			local nrK = if i <= 2 * PAR then i else OD_RAMKI + i - 2 * PAR
			self:_kostka(nrK, CF(p:Lerp(srG, x2)) * KAT(5 * x + i, 3 * x + 2 * i, 0), (0.20 + 0.035 * nr + 0.16 * los(i, 5)) * min(1, 9 * x) * (1 - 0.35 * x2), S[i % 6 + 1])
		end
	end
	-- fala ze stron, potem fala z godła, a przy pełnej liczbie kwadrat z kostek po ziemi
	local x, fala = wyb / 0.42, 0
	if x < 1 and g < 0.05 then
		fala = 1
	elseif g >= 0 and g < 0.55 then
		fala, x = 2, g / 0.55
	elseif fin > 0 and M.ziemia > 0 then
		x = (fin - min(fin // ODSTEP[nr], M.ziemia - 1) * ODSTEP[nr]) / 0.80
		if x < 1 then fala = 3 end
	end
	local ku = if s.kamP then (s.kamP - srG).Unit else n
	local gx = Y:Cross(ku).Unit
	local ekran = CFrame.fromMatrix(srG, gx, ku:Cross(gx), ku) -- płaszczyzna godła, przodem do kamery
	if wlasny and fala < 3 then fala = 0 end -- rozprysk, kręgi na wodzie i fala uderzeniowa są ich własne
	if fala == 3 and ruch == "platki" then -- SILENT LOTUS: zamiast klocków po ziemi rozchodzi się cichy krąg na wodzie
		self:_krag(OD_RAMKI2, W_RAMCE, cf * CF(0, 0.25, -0.6), 1.6 + 12.5 * wyjscie(x, 2.4), 1 - x)
	elseif fala > 0 then
		for i = 1, W_RAMCE do
			local q = obwod((i - 0.5) / W_RAMCE * 4)
			local z = OD_RAMKI2 + i
			if fala == 1 then self:_kostka(z, plasko * CF(q * (0.9 + (2.2 + 0.5 * nr) * wyjscie(x)) + V3(0, 0, 0.4)), (0.24 + 0.03 * nr) * (1 - x) ^ 0.7, S[i % 2 + 1])
			elseif fala == 2 then self:_kostka(z, ekran * CF(q * GODLO[nr][2] * (0.35 + (0.42 + 0.05 * nr) * wyjscie(x)) - V3(0, 0, 0.6)), (0.12 + 0.03 * nr) * (GODLO[nr][2] / 3.2) * (1 - x) ^ 0.7, S[i % 2 + 1])
			else
				local r = 1.4 + (2.6 + 1.25 * nr) * wyjscie(x, 2.4)
				self:_kostka(z, cf * CF(q.X * r, 0.25 + 0.5 * sin(pi * min(1, 1.6 * x)), q.Y * r - 0.6), (0.34 + 0.07 * nr) * (1 - x) ^ 0.6, if ruch == "banki" then (if i % 2 == 0 then PIANA else BLEKIT) else S[i % 3 + 1])
			end
		end
	end
	if wlasny then return self[wlasny](self, s, e, o, wyb, tw, fin, g, gb, srG, ekran, wierszGodla(nr, s.w.skill)) end
	if ruch == "sen" and g > 0 and gb > 0.2 then -- schody bez końca: te same, po których szedł sen
		local u = wyjscie(min(1, g / 0.8), 3) * (1 + (if fin > 0 then 0.22 * exp(-4 * fin) * cos(8 * fin) else 0))
		local ILE = SNOPOW * W_SNOPIE + W_RAMCE
		for i = 1, ILE do
			local a = TAU * i / ILE + 0.42 * g + 2.4 * (1 - wyjscie(min(1, g / 1.1), 3)) + (if fin > 0 then 1.6 * wyjscie(min(1, fin / 1.4), 3) else 0)
			self:_plytka(OD_SNOPOW + i, schodek(cf, cf:PointToObjectSpace(srG), 0.90 * gb * u, a, 0.72), V3(0.115, 0.045, 0.20) * (gb * min(1, 3 * g)), L.E(STOPNIE[i % 4 + 1]))
		end
	elseif ruch == "kartki" and g > 0 then self:_wstazka(s, e, OD_RAMKI)
	-- kostki krążą dookoła godła, od rzadkich
	elseif g > 0 and M.orb > 0 and gb > 0.2 then
		local ile, w = M.orb, gladko(0, 0.4, g)
		local r = gb * (0.80 + 0.5 * (1 - w)) * (1 + (if fin > 0 then 0.35 * exp(-5 * fin) * cos(9 * fin) else 0))
		local pr = 1.5 + 0.12 * nr
		for i = 1, ile do
			if nr >= 6 then -- perły dookoła grzywy: krążą w płaszczyźnie godła, przeciwnie niż promienie, więc nie zasłaniają pyska
				local a = TAU * i / ile - 0.7 * g - (if fin > 0 then 3 * wyjscie(min(1, fin / 1.2), 3) else 0)
				self:_kostka(OD_RAMKI + i, ekran * CF(0.86 * r * sin(a), 0.86 * r * cos(a), 0.02 * gb) * KAT(0, 0, -a), w * gb * (0.060 + 0.012 * sin(5 * g + 2 * i)), S[i % 2 + 1])
				continue
			end
			local druga = nr >= 5 and i % 2 == 0 -- dwa skrzyżowane pierścienie
			local a = TAU * i / ile + (if druga then -pr else pr) * g + (if fin > 0 then 3 * wyjscie(min(1, fin / 1.2), 3) else 0)
			local p = V3(r * cos(a), (if druga then -0.36 else 0.36) * r * sin(a + 0.6), r * sin(a))
			self:_kostka(OD_RAMKI + i, CF(srG) * cf.Rotation * CF(p) * KAT(0, -a, 0), w * gb * (0.050 + 0.007 * nr) * (0.8 + 0.2 * sin(6 * g + 2 * i)), S[i % 4 + 1])
		end
	end
	-- snopy: przy wybuchu z grzbietu, potem od rzadkich stoją za godłem; przy MYTHIC to promienie słońca dookoła godła
	for i = 1, if ruch == "sen" and g > 0 then 0 else SNOPOW do
		local ud = exp(-5 * wyb) + (if fin > 0 then 0.22 * nr * exp(-1.6 * fin) else 0)
		local a = min(1, M.snop + 0.8 * ud)
		if a < 0.04 then break end
		for j = 1, W_SNOPIE do
			local z = OD_SNOPOW + (i - 1) * W_SNOPIE + j
			local y = (j + (0.9 + 0.1 * nr) * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
			if nr >= 6 then -- dziesięć schodkowych promieni powoli obraca się za godłem
				local p, dalej = (i - 1) * 2 + (j - 1) // 2, (j - 1) % 2
				local wz = wyjscie(clamp((g - 0.12 - 0.02 * p - 0.10 * dalej) / 0.34, 0, 1), 3)
				if wz < 0.05 then continue end
				local a = TAU * p / 10 + 0.32 * g
				local dl = (if dalej == 0 then 0.32 else 0.56) * wz * (1 + (if fin > 0 then 0.5 * exp(-3 * fin) else 0) + 0.05 * sin(3 * g + 2.1 * p))
				local od = if dalej == 0 then 0.50 else 0.86
				self:_plytka(z, ekran * KAT(0, 0, a) * CF(0, gb * (od + dl / 2), -0.12 * gb), V3(gb * (if dalej == 0 then 0.10 else 0.19), gb * dl, 0.05 * gb), if tajne then S[p % 5 + 1] elseif p % 2 == 0 then S[1] else self.zloto)
			else
				local dlg = 1.5 + 0.42 * nr + (if fin > 0 then 0.6 * nr else 2.0) * min(1, ud)
				local bok = (i - (SNOPOW + 1) / 2) * 0.42
				self:_kostka(z, plasko * CF(V3(bok, 0.35 * sin(i * 2.4), 0) + V3(bok * (0.8 + 0.35 * dlg), 0, dlg) * y), (0.30 + 0.03 * nr) * a ^ 0.7 * min(1, 6 * y) * (1 - y) ^ 0.6, S[(i + j) % 3 + 1])
			end
		end
	end
	if g < 0 then return end
	if tajne then return self:_ruch(s, e, 1) end
	-- iskry: rozprysk z godła, potem spokojny strumień ze stron; legenda tryska złotą fontanną
	local q = if fin > 0 and nr >= 2 then fin else g
	for i = od1, PAR do
		if i - od1 >= M.isk then break end
		local y = q / (0.45 + 0.35 * los(i, 1))
		local kr = KAT(3 * e + i, 2 * e + 2 * i, 0)
		if y < 1 then
			local a = TAU * (i + los(i, 2)) / M.isk
			local v = 2.4 + 0.45 * nr + 1.4 * los(i, 4)
			iskra(self, i, function(z)
				local w = 1 - (1 - max(0, z)) ^ 2.6
				return srG + prawo * (v * cos(a) * w) + V3(0, v * sin(a) * w - 1.4 * z * z, 0) + n * (0.8 * los(i, 3) * w)
			end, y, 0.12, 0.30 * (1 - y) ^ 0.7, kr, S[i % 6 + 1], S[2])
			continue
		end
		if M.font and fin > 0 and fin < 5 then
			local ZYCIE = 1.15 + 0.35 * los(i, 1)
			local c = fin + 3 * los(i, 2)
			local z0, k = c % ZYCIE, c // ZYCIE + i * 7
			local a = TAU * los(k, 3)
			local vx, vy = 1.3 + 1.7 * los(k, 4), 8.0 + 2.2 * los(k, 5)
			iskra(self, i, function(z)
				local t = max(0, z) * ZYCIE
				return sr + V3(vx * cos(a) * t, vy * t - 9.5 * t * t, vx * sin(a) * t)
			end, z0 / ZYCIE, 0.05, 0.34 * min(1, 10 * z0) * (1 - z0 / ZYCIE) ^ 0.5, kr, S[i % 4 + 1], S[2])
			continue
		end
		local ZYCIE = 0.8 + 0.5 * los(i, 1)
		local z0 = ((e + 3 * los(i, 2)) % ZYCIE) / ZYCIE
		local k = (e + 3 * los(i, 2)) // ZYCIE + i * 7
		iskra(self, i, function(z)
			local bok = (los(k, 3) - 0.5) * 2.8 * (0.55 + 0.6 * z) + 0.22 * sin(z * 5 + i)
			return sr + prawo * bok + wg * ((los(k, 4) - 0.5) * 1.8 + 0.8 * z) + n * (0.1 + (1.7 + 1.1 * los(k, 5)) * (1 - (1 - z) ^ 2))
		end, z0, 0.09, 0.24 * min(1, z0 * 8) * (1 - z0) ^ 0.8, kr, S[i % 6 + 1], S[2])
	end
	if wicher then self:_wicher(s, e, 1, 4.6, 6.2) end
end

-- barwa stron: → barwa, jak mocno barwi (0–1), puls po ostatniej zmianie (1 → 0). kl: szczebel tej kartki albo nil, gdy leci na oślep; notes: id notatnika
function E.odcien(nrKartki, notes, kl, rz) return if rz then BLADE[rz.nr]:Lerp(BARWY[rz.nr], min(0.9, 0.40 + 0.10 * kl)) elseif nrKartki < 1 then BLYSK else (if TEMATY[notes] then TEMATY[notes].swiatlo else NEUTRALNE)[nrKartki % 2 + 1] end
E.BLYSK = BLYSK

function E:usun()
	self.koniec = true
	self.cc:Destroy()
	self.dom:Destroy()
end
return E
