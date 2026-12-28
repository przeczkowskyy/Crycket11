-- Animowane banery sklepu za Robux i kręcące się ikony. Obrazki: wspolne/AtlasSklep2.luau (składa je narzedzia/mix/ui_sklep2.py z rysunków Blendera: swiat/sklep_baner i swiat/midas/warstwy). Podgląd z ruchem: swiat/sklep_baner/podglad.py.
--   b = Baner.nowy(rodzic, rodzaj, szer, wys, op)
--       rodzaj: "kula" sala tronowa w chmurach (samo tło) | "grupa" stadion pełen zwierzaków, macha Captain Corgi | "midas" strzał premium
--       op: { napis = true }: baner strzału sam pokazuje z lewej swoją nazwę z klocków; bez tego lewa strona zostaje wolna na napisy
--   b:klatka(t);  b:dopasuj(szer, wys);  b:usun();  b.dom: ramka banera, sama się przycina (Position i ZIndex ustawia wołający)
--   f = Baner.film(rodzic, nazwa, wl)   nazwa: "kula" | "moneta" | "piorun" | "kapitan" | "iskra";  f.n: ImageLabel;  wl jak w ImageLabel i Razy: ile razy większy (całe liczby, żeby piksele były równe)
--   f:klatka(t);  f:usun()
-- Wymiary w jednostkach ekranu. Rysunki stoją na dole ramki, a w poziomie rozkładają się od środka, więc pasuje każda wielkość do 936 jednostek szerokości.
-- Cały ruch jest czystą funkcją czasu t (sekundy): nic się nie rozjeżdża, a to, co zawraca (obłoki, monety), robi to poza ramką. Kto wyłączył animacje w Robloxie (ReducedMotionEnabled), ten widzi nieruchomą scenę.
-- Nic się tu nie obraca, bo obróconych elementów ramka by nie przycięła: promienie kręcą się przenikaniem trzech obrazków.
local GuiService = game:GetService("GuiService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local ATLAS = require(Crycket:WaitForChild("AtlasSklep2"))
local UO, V2, RGB = UDim2.fromOffset, Vector2.new, Color3.fromRGB
local sin, abs, floor, max, min, clamp, pi = math.sin, math.abs, math.floor, math.max, math.min, math.clamp, math.pi
local Baner, Film, Warstwa = {}, {}, {}
Baner.__index, Film.__index, Warstwa.__index = Baner, Film, Warstwa
local NA_SEKUNDE = 30 -- tyle razy na sekundę liczy się scena; ruch i tak idzie skokami co piksel rysunku

local function czesc(nazwa)
	local a = ATLAS.czesci[nazwa]
	if not a then error("sklep: nie ma obrazka „" .. tostring(nazwa) .. "”", 3) end
	return a
end
local function obraz(rodzic, nazwa, wl)
	local a, razy = czesc(nazwa), wl.Razy or 1
	local n = B.nowy("ImageLabel", { Name = nazwa, BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ResampleMode = if a.gladkie then Enum.ResamplerMode.Default else Enum.ResamplerMode.Pixelated,
		Image = ATLAS.obrazy[a[1]], ImageRectOffset = V2(a[2], a[3]), ImageRectSize = V2(a[4], a[5]), Size = UO(a[4] * a[6] * razy, a[5] * a[6] * razy) }, rodzic)
	for k, v in wl do if k ~= "Razy" then n[k] = v end end
	return n
end
local function los(i, s) local x = sin(i * 127.1 + s * 311.7) * 43758.5453 return x - floor(x) end -- stałe „losowe” 0–1
local function mieko(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end

---------------------------------------------------------------- film: klatki leżą w atlasie w siatce
local function pokaz(a, n, i) n.ImageRectOffset = V2(a[2] + (i % a.wRzedzie) * a[4], a[3] + i // a.wRzedzie * a[5]) end
function Baner.film(rodzic, nazwa, wl)
	return setmetatable({ a = czesc("film_" .. nazwa), n = obraz(rodzic, "film_" .. nazwa, wl or {}) }, Film)
end
function Film:klatka(t)
	local i = floor(t * self.a.fps) % self.a.klatek
	if i == self.i then return end
	self.i = i
	pokaz(self.a, self.n, i)
end
function Film:usun() self.n:Destroy() end

---------------------------------------------------------------- warstwa banera: pamięta, co już pokazuje, więc zapisuje tylko zmiany
local function warstwa(s, z, nazwa, wl) -- z: im więcej, tym bliżej
	wl = wl or {}
	wl.ZIndex, wl.AnchorPoint = z, V2(0, 0)
	local a = czesc(nazwa)
	return setmetatable({ n = obraz(s.dom, nazwa, wl), a = a, w = a[4] * a[6], h = a[5] * a[6] }, Warstwa)
end
function Warstwa:na(x, y) -- lewy górny róg, zawsze na siatce pikseli rysunku
	x, y = 2 * floor(x / 2 + 0.5), 2 * floor(y / 2 + 0.5)
	if x == self.x and y == self.y then return end
	self.x, self.y = x, y
	self.n.Position = UO(x, y)
end
function Warstwa:naWolno(x, y) -- warstwy strzału są gładkie: co pół jednostki
	x, y = floor(2 * x + 0.5) / 2, floor(2 * y + 0.5) / 2
	if x == self.x and y == self.y then return end
	self.x, self.y = x, y
	self.n.Position = UO(x, y)
end
function Warstwa:kryj(a) -- 0 nie widać, 1 pełny
	a = floor(clamp(a, 0, 1) * 60 + 0.5) / 60
	if a == self.k then return end
	self.k = a
	self.n.ImageTransparency, self.n.Visible = 1 - a, a > 0
end
function Warstwa:klatka(i)
	if i == self.i then return end
	self.i = i
	pokaz(self.a, self.n, i)
end
function Warstwa:miara(w, h) self.w, self.h, self.n.Size = w, h, UO(w, h) end
function Warstwa:ruch(t) self:klatka(floor(t * self.a.fps) % self.a.klatek) end

---------------------------------------------------------------- części wspólne kilku banerów
-- trzy obrazki tych samych promieni, każdy przesunięty o 1/3 wzoru: razem świecą zawsze tak samo, a wzór wędruje dookoła
local function promienie(s, z, barwa)
	local p = {}
	for i = 1, 3 do p[i] = warstwa(s, z, "b_promien" .. i, { ImageColor3 = barwa }) end
	return p
end
local function swiec(p, t, a, b) for i, w in p do w:kryj(a + b * (0.5 + 0.5 * sin(2 * pi * (t * 0.22 + i / 3)))) end end
-- obłoki: dwie kopie jedna za drugą; dy jest stałe, v: jednostek na sekundę
local function pas(s, z, nazwa) return { warstwa(s, z, nazwa), warstwa(s, z, nazwa) } end
local function plyn(p, x0, x, y)
	local w = p[1].w
	x = x0 + x % w
	p[1]:na(x, y)
	p[2]:na(x - w, y)
end
-- iskry: zapalają się w coraz innym miejscu, każda najwyżej raz na 2 sekundy
local function iskry(s, z, ile)
	local p = {}
	for i = 1, ile do p[i] = warstwa(s, z, "film_iskra") end
	return p
end
local OKRES = 2.4
local function migocz(p, t, gdzie) -- gdzie(los1, los2, nr) → x, y środka
	for i, w in p do
		local u = t / OKRES + i / #p + 0.35 / #p
		local k = floor((u % 1) * OKRES * w.a.fps)
		w:kryj(if k < w.a.klatek then 1 else 0)
		if k < w.a.klatek then
			local nr = floor(u)
			local x, y = gdzie(los(i, nr), los(i + 20, nr), i)
			w:klatka(k)
			w:na(x - w.w / 2, y - w.h / 2)
		end
	end
end

---------------------------------------------------------------- „kula”: sala tronowa w chmurach. Kulę, zwierzaki i logo stawia na niej sklep
local KULA = {}
local MONETY_K = { { -196, 58, 0.10 }, { -118, 44, 0.62 }, { 92, 50, 0.30 }, { 164, 62, 0.86 }, { 226, 46, 0.45 } } -- od środka, jednostek na sekundę, gdzie zaczyna
function KULA.nowa(s)
	s.niebo = warstwa(s, 1, "b_kula_niebo")
	s.blask = warstwa(s, 2, "b_kula_blask", { ImageColor3 = RGB(255, 190, 220) })
	s.prom = promienie(s, 3, RGB(255, 186, 226))
	s.dal = warstwa(s, 4, "b_kula_dal")
	s.obl1 = pas(s, 5, "b_kula_obloki1")
	s.kol, s.flagi, s.monety = {}, {}, {}
	for i = 1, 4 do s.kol[i] = warstwa(s, 6, "b_kula_kolumna") end
	for i = 1, 2 do s.flagi[i] = warstwa(s, 7, "b_kula_flaga") end
	s.podium = warstwa(s, 8, "b_kula_podium")
	for i in MONETY_K do s.monety[i] = warstwa(s, 9, "film_moneta") end
	s.obl2 = pas(s, 10, "b_kula_obloki2")
	s.iskry = iskry(s, 11, 4)
end
function KULA.uloz(s, W, H)
	s.sr = V2(W / 2, H - 66) -- tu sklep stawia kulę
	s.niebo:miara(W, H)
	s.niebo:na(0, 0)
	s.blask:na(s.sr.X - s.blask.w / 2, s.sr.Y - s.blask.h / 2)
	s.blask:kryj(0.55)
	for _, p in s.prom do p:na(s.sr.X - 320, s.sr.Y - 72) end
	s.dal:na(s.sr.X - s.dal.w / 2, H - 100)
	for i, x in { -0.012, 0.258, 0.692, 0.948 } do s.kol[i]:na(W * x - 4, H - 132) end
	for i, x in { 0.345, 0.655 } do s.flagi[i]:na(W * x - 30, H - 134) end
	s.podium:na(s.sr.X - s.podium.w / 2, H - 42)
end
function KULA.klatka(s, t)
	local W, H, sr = s.szer, s.wys, s.sr
	swiec(s.prom, t, 0.30, 0.55)
	plyn(s.obl1, 0, 12 * t + 200, H - 60)
	plyn(s.obl2, 0, -20 * t, H - 28)
	for i, w in s.flagi do w:klatka((floor(t * w.a.fps) + 3 * i) % w.a.klatek) end
	local D = H + 72
	for i, m in MONETY_K do
		local w = s.monety[i]
		w:ruch(t + i * 0.31)
		w:na(sr.X + m[1] - 16, -36 + (t * m[2] + m[3] * D) % D)
	end
	migocz(s.iskry, t, function(a, b) return W * (0.29 + 0.42 * a), 14 + (H - 60) * b end)
end

---------------------------------------------------------------- „grupa”: stadion pełen zwierzaków w szalikach klubu
local GRUPA = {}
local KONFETTI = { RGB(255, 206, 70), RGB(196, 128, 255), RGB(255, 255, 255), RGB(255, 150, 200), RGB(255, 206, 70), RGB(150, 200, 255), RGB(196, 128, 255), RGB(255, 170, 60), RGB(255, 255, 255), RGB(255, 206, 70) }
function GRUPA.nowa(s)
	s.niebo = warstwa(s, 1, "b_grupa_niebo")
	s.trybuna = warstwa(s, 2, "b_grupa_trybuna")
	s.r3 = warstwa(s, 3, "b_grupa_rzad3", { ImageColor3 = RGB(196, 176, 226) }) -- im dalej, tym ciemniej
	s.r2 = { warstwa(s, 4, "b_grupa_rzad2a", { ImageColor3 = RGB(224, 208, 242) }), warstwa(s, 4, "b_grupa_rzad2b", { ImageColor3 = RGB(224, 208, 242) }) }
	s.r1 = { warstwa(s, 5, "b_grupa_rzad1a"), warstwa(s, 5, "b_grupa_rzad1b") }
	s.snopy = { warstwa(s, 6, "b_grupa_snop1", { ImageColor3 = RGB(255, 240, 190) }), warstwa(s, 6, "b_grupa_snop2", { ImageColor3 = RGB(255, 240, 190) }) }
	s.lampy = { warstwa(s, 7, "b_grupa_reflektor"), warstwa(s, 7, "b_grupa_reflektor") }
	s.bandy = warstwa(s, 8, "b_grupa_bandy")
	s.murawa = warstwa(s, 8, "b_grupa_murawa")
	s.cien = warstwa(s, 9, "b_cien") -- z lewej ciemniej: tam stoją napisy
	s.konf = {}
	for i, k in KONFETTI do s.konf[i] = { n = B.ramka(s.dom, { Name = "Konfetti", BackgroundTransparency = 0, BackgroundColor3 = k, BorderSizePixel = 0, ZIndex = 10 }) } end
	s.pies = warstwa(s, 11, "film_kapitan")
	s.iskry = iskry(s, 12, 1)
end
function GRUPA.uloz(s, W, H)
	local g = H - 28 -- tu kończą się bandy i zaczyna murawa
	s.lewo = W / 2 - 468 -- warstwy mają 936 jednostek i stoją środkiem w środku
	s.px = min(690, W - 84) + max(0, s.lewo) -- środek psa
	s.niebo:miara(W, H)
	s.niebo:na(0, 0)
	s.trybuna:na(s.lewo, g - 122)
	s.bandy:na(s.lewo, g - 22)
	s.murawa:na(s.lewo, g - 2)
	s.cien:miara(936, H)
	s.cien:na(min(0, s.lewo), 0)
	for i, x in { 472, 628 } do s.snopy[i]:na(s.px - 690 + x, 16) end
	for i, x in { 472, 828 } do s.lampy[i]:na(s.px - 690 + x, -14) end
	s.pies:na(s.px - s.pies.w / 2, H - 2 - s.pies.h)
end
local function hop(t, f, ile) return -ile * abs(sin(pi * (t * 1.6 + f))) end -- cały rząd podskakuje, sąsiednie nie naraz
function GRUPA.klatka(s, t)
	local W, H = s.szer, s.wys
	local b = H - 50 -- górny brzeg band
	s.r3:na(s.lewo, b - 120 + hop(t, 0.30, 3))
	for i, f in { 0.15, 0.65 } do s.r2[i]:na(s.lewo, b - 108 + hop(t, f, 6)) end
	for i, f in { 0, 0.5 } do s.r1[i]:na(s.lewo, b - 90 + hop(t, f, 6)) end
	for i, w in s.snopy do w:kryj(0.74 + 0.26 * sin(t * 1.3 + 2.6 * i)) end
	s.pies:ruch(t)
	local D = H + 24
	for i, w in s.konf do
		local x = W * (0.47 + 0.52 * los(i, 3)) + 10 * sin(t * 1.7 + i * 2.1)
		local y = -12 + (t * (34 + 26 * los(i, 5)) + D * los(i, 7)) % D
		local waski = (floor(t * 3 + i * 0.4) + i) % 3 == 0 -- papierek obraca się: raz widać go z boku
		x, y = 2 * floor(x / 2), 2 * floor(y / 2)
		if x ~= w.x or y ~= w.y then w.x, w.y, w.n.Position = x, y, UO(x, y) end
		if waski ~= w.waski then w.waski, w.n.Size = waski, if waski then UO(8, 2) else UO(6, 8) end
	end
	migocz(s.iskry, t, function(a, c) return s.px + 60 + 120 * a, 16 + 70 * c end)
end

---------------------------------------------------------------- „midas”: strzał premium. Warstwy i plan ruchu: swiat/midas i robocze/sklep2/MIDAS.md
-- Kadr z Blendera ma 2048 × 578; tu 0,4 jednostki na jego piksel, prawy dolny róg kadru w prawym dolnym rogu banera.
local MIDAS = {}
local PETLA, UDERZA = 6, 0.62 -- co tyle sekund łapa przybija pieczęć; chwila uderzenia
local MONETY_M = { { 486, 40, 0.05, 0.62 }, { 528, 52, 0.55, 0.8 }, { 566, 34, 0.30, 0.52 }, { 612, 46, 0.80, 0.7 }, { 650, 38, 0.18, 0.56 }, { 690, 56, 0.68, 0.86 }, { 716, 42, 0.42, 0.62 } } -- x, jednostek na sekundę, gdzie zaczyna, wielkość
local function blik(w) -- światło biegnie po sylwetce: przezroczyste jest wszystko poza wąskim skosem
	return B.nowy("UIGradient", { Rotation = 22, Offset = V2(-1.2, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.36, 1), NumberSequenceKeypoint.new(0.46, 0.35), NumberSequenceKeypoint.new(0.54, 0.35), NumberSequenceKeypoint.new(0.64, 1), NumberSequenceKeypoint.new(1, 1) }) }, w.n)
end
function MIDAS.nowa(s)
	s.tlo = {}
	for i = 1, 3 do s.tlo[i] = warstwa(s, i, "b_midas_tlo" .. i) end
	s.trawa = warstwa(s, 4, "b_midas_trawa")
	s.cien = warstwa(s, 5, "b_cien") -- z lewej ciemniej, ale tylko tło i trawa
	s.luna = warstwa(s, 5, "b_kula_blask", { ImageColor3 = RGB(255, 128, 120) }) -- łuna za łapą, rozbłyska miękko przy uderzeniu
	s.lapa = warstwa(s, 6, "b_midas_lapa")
	s.blikL = warstwa(s, 6, "b_midas_blik_lapa")
	s.blikLG = blik(s.blikL)
	s.pilka = warstwa(s, 7, "b_midas_pilka")
	s.monety = {}
	for i in MONETY_M do s.monety[i] = warstwa(s, 8, "b_midas_moneta") end
	s.pyl = warstwa(s, 9, "b_midas_iskry")
	s.kot = warstwa(s, 11, "b_midas_kot")
	if s.op.napis then
		s.napis = warstwa(s, 12, "b_midas_napis")
		s.blikN = warstwa(s, 13, "b_midas_blik_napis")
		s.blikNG = blik(s.blikN)
	end
	s.iskry = iskry(s, 14, 3)
end
function MIDAS.uloz(s, W, H)
	local q = min(H / 224, (if s.op.napis then 1.15 else 0.58) * W / 462) -- łapa i kot zajmują z prawej 462 jednostki
	s.q, s.x0, s.y0 = q, W - 819.2 * q, H - 224 * q
	local function miara(w, szer, wys) w:miara(szer * q, wys * q) end
	-- środek promieni za środkiem łapy (w kadrze 1198, 266), wzór sięga za lewy brzeg i do góry
	local sx, sy = s.x0 + 479 * q, s.y0 + 106 * q
	local r = max(1, sx / 551, (W - sx) / 391, sy / 122, (H - sy) / 144)
	for _, w in s.tlo do
		w:miara(942.4 * r, 266 * r)
		w:na(sx - 551 * r, sy - 122 * r)
	end
	s.trawa:miara(W, 91.6 * q)
	miara(s.pilka, 126, 128.8)
	miara(s.kot, 263.6, 231.2)
	miara(s.pyl, 257.6, 217.2)
	for i, m in MONETY_M do miara(s.monety[i], 54.4 * m[4], 51.2 * m[4]) end
	s.cien:miara(936 * q, H)
	s.cien:na(min(0, s.x0), 0)
	s.cien:kryj(0.45)
	s.luna:miara(430 * q, 256 * q)
	s.luna:na(sx - 215 * q, sy - 128 * q)
	if s.napis then
		miara(s.napis, 357.6 * 0.8, 164.4 * 0.8)
		miara(s.blikN, 357.6 * 0.8, 164.4 * 0.8)
		s.napis:naWolno(8, s.y0 + 6 * q)
		s.blikN:naWolno(8, s.y0 + 6 * q)
	end
end
function MIDAS.klatka(s, t)
	local W, H, q, x0, y0 = s.szer, s.wys, s.q, s.x0, s.y0
	-- tło: obrazek 1 → 2 → 3 → 1; każdy następny pojawia się nad poprzednim, więc jasność nie faluje
	local p = t / 2 % 3
	s.tlo[2]:kryj(if p < 2 then mieko(p) else 0)
	s.tlo[3]:kryj(if p < 2 then mieko(p - 1) else 1 - mieko(p - 2))
	-- pieczęć: łapa wznosi się, spada, wraca; trawa, piłka i kot podskakują
	local u = t % PETLA
	local wzlot = 9 + min(40, y0 / q * 0.35) -- na wyższym banerze łapa bierze większy zamach
	local ly, skala = 0, 1
	if u < 0.5 then
		local v = mieko(u / 0.5)
		ly, skala = -wzlot * v, 1 - 0.05 * v
	elseif u < UDERZA then
		local v = ((u - 0.5) / (UDERZA - 0.5)) ^ 2
		ly, skala = -wzlot + (wzlot + 5) * v, 0.95 + 0.11 * v
	elseif u < 1.05 then
		local v = (1 - (u - UDERZA) / (1.05 - UDERZA)) ^ 2
		ly, skala = 5 * v, 1 + 0.06 * v
	else
		ly = 1.6 * sin(2 * pi * (u - 1.05) / 2.475) -- dwa oddechy do następnej pieczęci
	end
	local po = u - UDERZA -- sekund od uderzenia
	local skok = if po > 0 and po < 0.36 then sin(pi * po / 0.36) else 0
	local lw, lh = 244.8 * q * skala, 212.8 * q * skala
	if lw ~= s.lw then
		s.lw = lw
		s.lapa:miara(lw, lh)
		s.blikL:miara(lw, lh)
	end
	local lx = x0 + (356.8 + 122.4) * q - lw / 2
	ly = y0 + (106.4 + ly) * q - lh / 2
	s.lapa:naWolno(lx, ly)
	s.blikL:naWolno(lx, ly)
	s.luna:kryj(0.2 + 0.05 * sin(2 * pi * t / 3) + (if po > 0 then 0.5 * min(1, po / 0.1) * max(0, 1 - po / 0.9) ^ 2 else 0))
	s.trawa:naWolno(0, y0 + (139.6 - 2.4 * skok) * q)
	s.pilka:naWolno(x0 + 342.8 * q, y0 + (102.4 + 1.6 * sin(2 * pi * t / 2) - 5 * skok) * q)
	s.kot:naWolno(x0 + 548 * q, y0 + (1.2 * sin(2 * pi * t / 3) + 1.2 - 3 * skok) * q)
	local D = H + 90 * q
	for i, m in MONETY_M do
		local w = s.monety[i]
		w:ruch(t + i * 0.17)
		w:naWolno(x0 + (m[1] - 116.8) * q, -46 * q + (t * m[2] * q + m[3] * D) % D)
	end
	-- złoty pył rozbłyska miękko po uderzeniu i słabiej w połowie pętli
	s.pyl:kryj(max(if po > 0 then 1 - po / 1.6 else 0, 0.55 * mieko(1 - abs(u - 3.8) / 0.9)))
	s.pyl:naWolno(x0 + 341.2 * q, y0)
	-- światło: najpierw przez nazwę, potem przez łapę
	if s.blikNG then s.blikNG.Offset = V2(-1.2 + 2.4 * clamp((u - 2) / 1.1, 0, 1), 0) end
	s.blikLG.Offset = V2(-1.2 + 2.4 * clamp((u - 2.7) / 1.0, 0, 1), 0)
	migocz(s.iskry, t, function(a, b, i) return x0 + (if i == 1 then 560 + 60 * a else 350 + 260 * a) * q, y0 + (16 + 120 * b) * q end)
	return W
end

---------------------------------------------------------------- wspólny zaczep
local RODZAJE = { kula = KULA, grupa = GRUPA, midas = MIDAS }
function Baner.nowy(rodzic, rodzaj, szer, wys, op)
	local s = setmetatable({ rodzaj = rodzaj, r = RODZAJE[rodzaj], op = op or {} }, Baner)
	if not s.r then error("sklep: nie ma banera „" .. tostring(rodzaj) .. "”", 2) end
	s.dom = B.ramka(rodzic, { Name = "Baner_" .. rodzaj, Size = UO(szer, wys), ClipsDescendants = true })
	s.r.nowa(s)
	s:dopasuj(szer, wys)
	return s
end
function Baner:dopasuj(szer, wys)
	self.szer, self.wys = szer, wys
	self.dom.Size = UO(szer, wys)
	self.r.uloz(self, szer, wys)
	self.r.klatka(self, self.t or 0)
end
function Baner:klatka(t)
	t = if GuiService.ReducedMotionEnabled then 0 else floor(t * NA_SEKUNDE) / NA_SEKUNDE
	if t == self.t then return end
	self.t = t
	self.r.klatka(self, t)
end
function Baner:usun() self.dom:Destroy() end
return Baner
