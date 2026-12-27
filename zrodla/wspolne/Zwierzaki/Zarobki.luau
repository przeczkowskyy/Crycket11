--!optimize 2
-- Napisy „(moneta) +1.2K/s” nad zwierzakami w zagrodach: moneta z łapką z atlasu ekranu i tekst z obrysem, bez tła. Zarobek przysyła serwer w opisie zwierzaka (dochod); bez niego liczy się z rodzaju, wariantu i wielkości (Wzory.dochod).
-- Woła to tylko Zagroda.luau; klient/Inni.luau chowa napisy na czas skilla, kapsuły i notatnika.
--   Zarobki.dodaj(g), Zarobki.zabierz(g)   -- zagroda (g.p: jej zwierzaki)     Zarobki.klatka(t)   -- co klatkę, liczy się 8 razy na sekundę
--   Zarobki.ustaw(p)                       -- napis za zwierzakiem             Zarobki.zdejmij(p)  Zarobki.schowaj()
-- Tanio na telefonie: napis powstaje dopiero wtedy, gdy ma być widoczny, naraz widać najwyżej MAKS, a dalej niż ZASIEG nie ma żadnego. Wielkość liter zmienia się skokami,
-- bo każda zmiana maluje napis od nowa. Napis wisi na punkcie przy ziemi, a nie na zwierzaku, więc nie drży przy każdym kroku.
-- Olbrzym jest wyższy od kadru, więc jego napis wisi najwyżej na wysokości PULAP, przed nim (bliżej kamery), jest większy i widać go z drugiego końca placu.
-- Gdy dwa napisy zachodzą na siebie na ekranie, zostaje bliższy.
local Wspolne = script.Parent.Parent
local Liczby = require(Wspolne:WaitForChild("Liczby"))
local Wzory = require(Wspolne:WaitForChild("Wzory"))
local Swiat = require(Wspolne:WaitForChild("Swiat"))
local Atlas, Grafiki = require(Wspolne:WaitForChild("Atlas")), require(Wspolne:WaitForChild("Grafiki"))
local V3, V2, UO = Vector3.new, Vector2.new, UDim2.fromOffset
local min, max, clamp, abs, floor, tan, rad = math.min, math.max, math.clamp, math.abs, math.floor, math.tan, math.rad
local N = { MAKS = 40, ZASIEG = 66 } -- ZASIEG: studa od kamery (kamera stoi 24 za kotkiem)
local PULAP, OLBRZYM, DALEJ = 12.5, 6.5, 50 -- najwyższe miejsce napisu; od jakiej skali zwierzak ma większe litery i o ile studów dalej je widać
local CO, WRACA = 0.12, 0.35 -- co ile sekund liczy się, który widać; po jakim czasie wraca zasłonięty
local ZNAKI = { ["1"] = 5, ["."] = 3, ["+"] = 7, ["/"] = 5, M = 7, T = 5, i = 3 } -- szerokość znaków w pikselach litery, reszta 6 (to samo co w Interfejs/Baza.luau)
local WIERSZ, LITERA, OD, DO = 12.5, 0.13, 1.5, 4 -- pole napisu w pikselach litery; piksel litery w studach i jego granice w punktach ekranu (na telefonie górna jest niższa)
local CZCIONKA = Font.new("rbxassetid://12187371840", Enum.FontWeight.Regular) -- Silkscreen; barwy jak B.ZIELEN i B.ATRAMENT
local ZIELEN, ATRAMENT = Color3.fromRGB(150, 240, 110), Color3.fromRGB(36, 26, 78)

local IKONA = Atlas.moneta_m -- 17 × 17 pikseli razem z granatowym obrysem; każdy ma pół piksela litery, więc moneta z obrysem jest wysoka jak litery ze swoim
local MONETA, ODSTEP = 8.5, 1 -- bok monety i przerwa przed tekstem, w pikselach litery
N.MONETA, N.ODSTEP = MONETA, ODSTEP -- dla podglądu
local ObrazMonety, RogMonety, PoleMonety = Grafiki[IKONA[1]], V2(IKONA[2], IKONA[3]), V2(IKONA[4], IKONA[5])

local zagrody = {}
local ost, ukryte = nil, true
function N.dodaj(g) table.insert(zagrody, g) end
function N.zabierz(g)
	local i = table.find(zagrody, g)
	if i then table.remove(zagrody, i) end
end
function N.zdejmij(p)
	if p.napis then p.napis.at:Destroy() end
	p.napis = nil
end
function N.tekst(p) return "+" .. Liczby.skrot(p.dochod or Wzory.dochod(p.id, p.wariant, p.rozmiar)) .. "/s" end
local function szer(tekst)
	local s = 0
	for i = 1, #tekst do s += ZNAKI[string.sub(tekst, i, i)] or 6 end
	return s
end

local function kotwica(g) -- niewidoczna część na środku zagrody; punkty napisów są w jej układzie, a sama jedzie razem ze światem
	if g.kotwica then return g.kotwica end
	local k = Instance.new("Part")
	k.Name, k.Size, k.Transparency = "Napisy", V3(1, 1, 1), 1
	k.Anchored, k.CanCollide, k.CanTouch, k.CanQuery, k.CastShadow = true, false, false, false, false
	k.CFrame = Swiat.lobby() * g.miejsce
	k.Parent = g.dom
	g.kotwica = k
	return k
end
local function zrob(g, p)
	local at = Instance.new("Attachment")
	at.Name = "Zarobek"
	local b = Instance.new("BillboardGui")
	b.LightInfluence, b.ResetOnSpawn, b.Enabled = 0, false, false
	b.SizeOffset = V2(0, 0.28) -- dół liter, a nie dół pola, stoi w punkcie nad głową
	local n = Instance.new("TextLabel")
	n.BackgroundTransparency, n.Size, n.FontFace, n.TextColor3 = 1, UDim2.fromScale(1, 1), CZCIONKA, ZIELEN
	n.RichText, n.Text = true, string.gsub(p.zarobek, "(%a+)/", '<font color="#FFDE60">%1</font>/') -- złoty skrót (K … Qa), bo B wygląda prawie jak 8
	local o = Instance.new("UIPadding")
	o.PaddingBottom, o.Parent = UDim.new(0.18, 0), n
	local s = Instance.new("UIStroke")
	s.Color, s.LineJoinMode, s.Parent = ATRAMENT, Enum.LineJoinMode.Miter, n
	local m = Instance.new("ImageLabel")
	m.Name, m.BackgroundTransparency, m.AnchorPoint = "Moneta", 1, V2(0.5, 0.5)
	m.ResampleMode, m.Image, m.ImageRectOffset, m.ImageRectSize = Enum.ResamplerMode.Pixelated, ObrazMonety, RogMonety, PoleMonety
	m.Parent, n.Parent, b.Parent, at.Parent = b, b, at, kotwica(g)
	p.napis = { at = at, b = b, n = n, s = s, m = m, jest = false }
	return p.napis
end
local function wysokosc(p) return min(PULAP, p.z.wys + 0.15 + 0.1 * p.z.k + p.skok) end
local function przed(p) return if p.z.wys > PULAP - 0.5 then 1.15 * p.z.r + 0.5 else 0 end -- o ile napis jest bliżej kamery niż środek zwierzaka
N.przed = przed -- dla podglądu
local function zasieg(p) return N.ZASIEG + (if p.z.k > OLBRZYM then DALEJ else 0) end
function N.ustaw(p)
	local w = p.napis
	if w and w.jest then w.at.Position = V3(p.x, wysokosc(p), p.y) end
end
local function pokaz(g, p, px)
	local w = p.napis or zrob(g, p)
	if w.px ~= px then
		w.px = px
		w.b.Size = UO(p.szer * px + 4 * px, WIERSZ * px)
		w.n.TextSize, w.s.Thickness = 10.24 * px, px
		w.n.Position = UO((MONETA + ODSTEP) / 2 * px, 0) -- moneta i tekst razem stoją na środku pola
		w.m.Size, w.m.Position = UO(MONETA * px, MONETA * px), UDim2.new(0.5, (MONETA - p.szer) / 2 * px, 0.5, 0.3 * px)
	end
	if not w.jest then
		w.jest, w.b.Enabled = true, true
		w.b.StudsOffset, w.b.MaxDistance = V3(0, 0, przed(p)), zasieg(p) + 15 -- skala zmienia się ze ściskiem
		N.ustaw(p)
	end
end
local function skryj(p)
	local w = p.napis
	if w and w.jest then w.jest, w.b.Enabled = false, false end
end
function N.schowaj()
	if ukryte then return end
	ukryte, ost = true, nil
	for _, g in zagrody do for _, p in g.p do skryj(p) end end
end

local lista = {}
local function blizej(a, b) return a.kolej < b.kolej end
function N.klatka(t)
	if ost and t >= ost and t - ost < CO then return end
	ost, ukryte = t, false
	local kam = workspace.CurrentCamera
	local ek = kam.ViewportSize
	local stud = ek.Y / 2 / tan(rad(kam.FieldOfView / 2)) -- ile punktów ekranu ma stud w odległości 1
	local px, py = ek.X / 2, ek.Y / 2
	local naj = clamp(floor(ek.Y / 75) / 2, 2, DO)
	table.clear(lista)
	local C = kam.CFrame:Inverse() * Swiat.lobby()
	for _, g in zagrody do
		if g.schowana then continue end -- razem z zagrodą nie ma jej w świecie
		local M = C * g.miejsce
		for _, p in g.p do
			local q = M * V3(p.x, wysokosc(p), p.y)
			local z = -q.Z - przed(p)
			local jest = p.napis ~= nil and p.napis.jest
			local x, y = q.X * stud / max(z, 1), -q.Y * stud / max(z, 1)
			if z < 4 or z > zasieg(p) + (if jest then 4 else 0) or abs(x) > px + 40 or abs(y) > py + 20 then
				skryj(p)
				continue
			end
			local lit = LITERA * stud / z * clamp(p.z.k / OLBRZYM * 1.3, 1, 2)
			local kr = jest and p.napis.px or 0
			if abs(lit - kr) > 0.35 then kr = floor(2 * lit + 0.5) / 2 end -- z zapasem, żeby wielkość nie skakała tam i z powrotem
			kr = clamp(kr, OD, naj)
			table.insert(lista, { g = g, p = p, x = x, y = y, px = kr, w = (p.szer + 2) * kr / 2, h = 4 * kr, kolej = z - (if jest then 2 else 0) }) -- widoczny ma pierwszeństwo: dwa równie bliskie nie migają na zmianę
		end
	end
	table.sort(lista, blizej)
	local n = 0 -- lista[1 … n] to już pokazane
	for i, a in lista do
		local p = a.p
		local zapas = if p.napis and p.napis.jest then 0.95 else 1.15 -- zasłonięty wraca dopiero z odstępem
		if n >= N.MAKS then
			p.kryj = t + WRACA
		else
			for j = 1, n do
				local b = lista[j]
				if abs(a.x - b.x) < zapas * (a.w + b.w) and abs(a.y - b.y) < zapas * (a.h + b.h) then
					p.kryj = t + WRACA
					break
				end
			end
		end
		if t >= (p.kryj or 0) then
			n += 1
			lista[i], lista[n] = lista[n], a
			pokaz(a.g, p, a.px)
		else
			skryj(p)
		end
	end
end
-- zwierzak dostaje napis (drugi raz po zmianie p.dochod: stary znika); samo pole tekstowe powstaje dopiero w `pokaz`
function N.nowy(p)
	N.zdejmij(p)
	p.zarobek = N.tekst(p)
	p.szer = MONETA + ODSTEP + szer(p.zarobek) -- cały napis z monetą, w pikselach litery
end
return N
