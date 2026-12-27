--!optimize 2
-- PAS 10, HAUNTED HOLLOW Z KLOCKÓW: strasznie-śmieszna dolina. Z daleka poznaje się ją po krzywym dworze z kocimi uszami i zielonymi oknami w prawym dalekim rogu; nad lewym wisi wielki limonkowy księżyc.
-- Wejście to dwie kamienne bramy z kocią buzią, latarniami i uszami nad szyldem, przy nich dynie. Po bokach omszałe kamienne kulisy, poskręcane drzewa, nagrobki z łapką, a nad nimi unoszą się uśmiechnięte duszki-kotki.
-- Od NEON CITY i COSMIC ARENA różni ją wszystko naraz: niebo ze śliwki w limonkę, zielona mszysta murawa z kremowymi liniami, pomarańcz dyń, mech i kamień. Żadnego błękitu i różu.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local E = require(Wspolne:WaitForChild("Siatki")).E -- barwa z ekranu → barwa Neonu
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasWidmo")),
	"rbxassetid://107462645947999", -- ZASTĘPCZY: assets/processed/Crycket11/C11AMixWidmo.png
	"rbxassetid://140527618332323", -- ZASTĘPCZY: assets/processed/Crycket11/C11AMixWidmoPapier.png
	"rbxassetid://124178712550854") -- ZASTĘPCZY: assets/processed/Crycket11/C11AMixWidmoNoc.png
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local ZAR, ZAR2, LIM, LIM2 = E(RGB(255, 190, 40)), E(RGB(255, 232, 110)), E(RGB(188, 240, 56)), E(RGB(216, 250, 104))
local NEON = { neon = { RGB(255, 255, 255), Enum.Material.Neon } } -- barwę Neonu niosą wierzchołki
local SPOD = RGB(140, 130, 170)

---------------------------------------------------------------- bryły
-- klocek z całych pól skóry, można go obrócić: 10 trójkątów, ze spodem 12; o: { gora = skóra wierzchu, przod = obrazek z przodu (−Z), spod = true }
local BRAK = {}
local function kos(z, skora, cf, r, o)
	o = o or BRAK
	local function pole(s) return "s_" .. s .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b") end
	local n, x, y, w = pole(skora), r.X / 2, r.Y / 2, r.Z / 2
	z:obszar(o.przod or n, cf * CF(0, -y, -w), r.X, r.Y):obszar(n, cf * CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y)
	for _, s in { -1, 1 } do z:obszar(n, cf * CF(s * x, -y, 0) * KAT(0, -s * pi / 2, 0), r.Z, r.Y) end
	z:obszar(if o.gora then pole(o.gora) else n, cf * CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z)
	if o.spod then z:obszar(n, cf * CF(0, -y, -w) * KAT(-pi / 2, 0, 0) * CF(0, -r.Z, 0), r.X, r.Z, SPOD) end
end
local function kostka(z, skora, x, y, w, sx, sy, sz, o) kos(z, skora, CF(x, y, w), V3(sx, sy, sz), o) end
local OMSZ, SPODEM, OMSZS = { gora = "mech" }, { spod = true }, { gora = "mech", spod = true }
local function krag(z, skora, cf, w, h, o) -- okrągły stopień o średnicy w: dwa klocki na krzyż
	kos(z, skora, cf, V3(w, h, w * 0.62), o)
	kos(z, skora, cf * CF(0, -0.03, 0), V3(w * 0.72, h - 0.06, w * 0.94), o) -- niższy o włos, żeby wierzchy nie leżały w jednym miejscu
end
local function swiatlo(z, kol, cf, r) -- świecący klocek w warstwie neonu, 12 trójkątów
	z.w = "neon"
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	for _, q in { { CF(0, -y, -w), r.X, r.Y }, { CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y }, { CF(x, -y, 0) * KAT(0, -pi / 2, 0), r.Z, r.Y }, { CF(-x, -y, 0) * KAT(0, pi / 2, 0), r.Z, r.Y }, { CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z }, { CF(0, -y, w) * KAT(-pi / 2, 0, 0), r.X, r.Z } } do z:obszar("mp", cf * q[1], q[2], q[3], kol) end
	z.w = ""
end
-- szybki okien w pikselach obrazka: { x0, y0, x1, y1 } od lewego górnego rogu; świecą, a ramę i szprosy daje obrazek pod nimi
local SZYBKI = {
	okno = { { 2, 5, 5, 9 }, { 7, 5, 10, 9 }, { 2, 10, 5, 13 }, { 7, 10, 10, 13 } },
	okno_d = { { 7, 4, 13, 9 }, { 2, 10, 6, 17 }, { 7, 10, 13, 17 }, { 14, 10, 18, 17 }, { 2, 18, 6, 23 }, { 7, 18, 13, 23 }, { 14, 18, 18, 23 } },
	drzwi = { { 5, 4, 13, 11 }, { 2, 11, 4, 22 }, { 14, 11, 16, 22 } },
}
local ROZM = { okno = { 12, 16 }, okno_d = { 20, 26 }, drzwi = { 18, 26 } }
local function naprzod(z, n, cf, sk, swieci) -- wycinanka przed ścianą, przód w −Z
	z:obraz(n, cf, { skala = sk })
	if not swieci then return end
	z.w = "neon"
	for i, q in SZYBKI[n] do z:obszar("mp", cf * CF((ROZM[n][1] - q[1] - q[3]) / 2 * sk / 4, (ROZM[n][2] - q[4]) * sk / 4, -0.04), (q[3] - q[1]) * sk / 4, (q[4] - q[2]) * sk / 4, if i % 3 == 1 then LIM2 else LIM) end
	z.w = ""
end
local function latarnia(z, cf, m) -- wisząca latarnia, zaczep w cf, wys. 4.2 m
	kos(z, "zel", cf * CF(0, -0.5 * m, 0), V3(0.35, 1, 0.35) * m)
	kos(z, "zel", cf * CF(0, -1.2 * m, 0), V3(1.3, 0.5, 1.3) * m)
	kos(z, "zel", cf * CF(0, -1.65 * m, 0), V3(2.3, 0.5, 2.3) * m, SPODEM)
	for i = 0, 3 do z:obszar("szyba", cf * KAT(0, i * pi / 2, 0) * CF(0, -3.8 * m, -0.9 * m), 1.8 * m, 1.95 * m) end
	kos(z, "zel", cf * CF(0, -4 * m, 0), V3(2.3, 0.5, 2.3) * m, SPODEM)
end
local function plomyk(z, cf, m) -- światło w szybach latarni z latarnia(z, cf, m)
	z.w = "neon"
	for i = 0, 3 do z:obszar("mp", cf * KAT(0, i * pi / 2, 0) * CF(0, -3.5 * m, -0.94 * m), 1.1 * m, 1.35 * m, LIM2) end
	z.w = ""
end
local function uszysko(z, cf, m) -- ucho dworu: dachówka z wielkim zielonym oknem, podstawa w cf, 8 × 9 m
	for i, w in { 8, 7, 5.6, 4.2, 2.8, 1.4 } do kos(z, "dach", cf * CF(0, (1.5 * i - 0.75) * m, 0), V3(w * m, 1.5 * m, 2.4 * m)) end
	for i, w in { 4.6, 3.6, 2.4, 1.2 } do
		kos(z, "limon", cf * CF(0, (1.3 * i - 0.1) * m, -1.1 * m), V3(w * m, 1.3 * m, 0.5 * m))
		if i < 4 then swiatlo(z, if i == 2 then LIM2 else LIM, cf * CF(0, (1.3 * i - 0.1) * m, -1.32 * m), V3((w - 1) * m, 0.9 * m, 0.2 * m)) end
	end
end
local function ucho(z, cf, m, tyl) -- kocie ucho ze schodków z zielonym oknem w środku, podstawa w cf, 6 × 6.6 m; tyl: światło także z tyłu
	for i, w in { 6, 4.6, 3.2, 1.9, 0.9 } do kos(z, "kam", cf * CF(0, (1.3 * i - 0.65) * m, 0), V3(w * m, 1.3 * m, 1.6 * m)) end
	for i, w in { 3.2, 2, 0.9 } do for _, s in if tyl then { -1, 1 } else { -1 } do kos(z, "limon", cf * CF(0, (1.15 * i - 0.1) * m, s * 0.7 * m), V3(w * m, 1.15 * m, 0.4 * m)) end end
end
local function kepka(z, cf, m) -- kępa mchu: trzy klocki, wys. 1.6 m
	kos(z, "mech", cf * CF(0, 0.6 * m, 0), V3(2.6, 1.2, 2) * m)
	kos(z, "mech", cf * CF(1.5 * m, 0.4 * m, -0.6 * m), V3(1.6, 0.8, 1.6) * m)
	kos(z, "mech", cf * CF(-0.3 * m, 1.35 * m, 0.1 * m), V3(1.3, 0.5, 1.1) * m)
end
local function zwis(z, x, y, w, dl) -- mech zwisający z krawędzi: dwa schodki
	kostka(z, "mech", x, y - dl / 2, w, 1.5, dl, 0.5)
	kostka(z, "mech", x + 0.9, y - dl * 0.3, w, 0.9, dl * 0.6, 0.45)
	kostka(z, "mech", x - 0.2, y - dl - 0.3, w, 0.7, 0.8, 0.4)
end

local st = {
	Mi = Mi, ziemia = RGB(96, 104, 92), cien = RGB(34, 44, 40), linie = RGB(255, 246, 208), biel = S.biel, flaga = S.dynia,
	odmiany = { plyta = { "pl1", "pl2", "pl1", "pl2", "pl1", "pl3", "pl2", "pl1", "pl4" }, laka = { "lak1", "lak2" } },
	trybuna = { S.kam, S.siedz },
	sciezka = { S.mech, S.dynia }, szyld = { y = 13.2, z = -3, m = 0.24, rama = S.nagr, rama2 = S.nagr },
}
function st.pole(x, z) -- przy boisku bruk z mchem, dalej omszała trawa; brzeg schodkowy
	return if abs(x) < 42 + DX + 2 * floor(3 * los(floor(z / 4), if x > 0 then 1 else 2, 5)) then "plyta" else "laka"
end
function st.slupek(z, q) -- drewniany pal z jasnym czubem
	kostka(z, "deski", 0, 0.95, q, 1.05, 1.9, 1.05)
	kostka(z, "biel", 0, 2.1, q, 1.2, 0.45, 1.2)
end
function st.przeslo(z, q, dl)
	kostka(z, "deski", 0, 1.5, q, 0.5, 0.55, dl - 0.9)
	kostka(z, "deski", 0, 0.7, q, 0.45, 0.4, dl - 0.9)
end

---------------------------------------------------------------- ściana: omszały murek, na nim żelazne pręty z kocimi uszkami; widać przez nie wzgórza
local MUREK = { { 3, 2, 2, 3, 3, 2, 2, 2, 3 }, { 3, 3, 2, 2, 2, 3, 2, 3, 3 } } -- ile klocków w górę
function st.mur(z, i)
	z:bryla(function(x, y)
		local h, e = MUREK[i][floor(x) + 5], floor(y / 3)
		if e >= h then return nil end
		return if e == h - 1 then (if h == 3 or i == 2 then S.omsz else S.kam) elseif e == 0 then S.kam_d else S.kam
	end, -4, 5, 0, 9, 0, 1, { gladki = true, wzdluz = "x" })
	for e = 0, 4 do
		local x = -6 + 3.6 * e + 0.2
		kos(z, "zel", CF(x, 7.2, 1) * KAT(0, 0, 0.05 * sin(e * 3 + i)), V3(0.5, 5.6, 0.5))
		for _, s in { -1, 1 } do kostka(z, "zel", x + s * 0.32, 10.3, 1, 0.36, 0.7, 0.5) end
	end
	kostka(z, "zel", 1, 9, 1, 18, 0.45, 0.35)
end
-- słup z latarnią-kotkiem: na granicy pasów i przy wejściu, przód w −Z, wys. 17
function st.wieza(z)
	kostka(z, "kam_d", 0, 0.8, 0, 6, 1.6, 6)
	kostka(z, "omsz", 0, 2.3, 0, 5, 1.4, 5, OMSZ)
	for i = 0, 2 do kostka(z, "kam", 0, 4.1 + 2.25 * i, 0, 3.9, 2.25, 3.9) end
	kostka(z, "omsz", 0, 10.2, 0, 5.4, 1.3, 5.4, OMSZS)
	C.pudlo(z, { bok = "oczy", gora = false }, -2.3, 2.3, 10.85, 13.9, -2.3, 2.3)
	kostka(z, "kam", 0, 14.4, 0, 5.4, 1, 5.4, SPODEM)
	kostka(z, "omsz_d", 0, 15.3, 0, 4.2, 0.9, 4.2, OMSZ)
	for _, s in { -1, 1 } do
		kostka(z, "kam", s * 1.8, 15.5, 0, 1.6, 1.3, 1.6)
		kostka(z, "kam", s * 2, 16.6, 0, 0.8, 0.9, 0.9)
	end
	for i = 0, 3 do z:obszar("szpara", KAT(0, i * pi / 2, 0) * CF(0, 4.2, -2), 1.8, 4) end
	kepka(z, CF(2.6, 0.6, -2.9) * KAT(0, 0.4, 0), 1)
	kepka(z, CF(-2.8, 0, -2.6) * KAT(0, 2, 0), 0.8)
end

---------------------------------------------------------------- dynia: 6 żeber na przekrój, buźka w −Z świeci
local function dynia(z) -- średnica 8.4, wys. 8 z ogonkiem
	for _, q in { { 0.9, 6.6, 1.8 }, { 3.4, 8.4, 3.6 }, { 5.8, 7, 1.4 } } do
		local y, w, h = q[1], q[2], q[3]
		kostka(z, "dynia", 0, y, 0, w, h, w * 0.66)
		kostka(z, "dynia", 0, y - 0.04, 0, w * 0.7, h - 0.08, w * 0.94)
	end
	for i = 0, 3 do kos(z, "dynia", KAT(0, pi / 4 + i * pi / 2, 0) * CF(0, 3.4, -3.35), V3(2.6, 3.3, 1)) end -- żebra na rogach
	kostka(z, "lodyga", 0, 6.8, 0, 2.6, 0.7, 2.4)
	kos(z, "lodyga", CF(0.2, 7.6, 0) * KAT(0, 0, -0.25), V3(1, 1.7, 1))
	kos(z, "lodyga", CF(0.9, 8.5, 0) * KAT(0, 0, -0.9), V3(0.8, 1.4, 0.8))
	kostka(z, "mech", 1.9, 6.6, 0.6, 1.8, 0.7, 1.8)
	local w = -3.96 -- przód najszerszego klocka jest na −3.948
	for _, s in { -1, 1 } do
		swiatlo(z, ZAR, CF(s * 1.55, 4.5, w), V3(1.3, 1, 0.24)) -- oko: skośne, z uszkiem
		swiatlo(z, ZAR, CF(s * 1.9, 5.05, w), V3(0.6, 0.5, 0.24))
		swiatlo(z, ZAR2, CF(s * 1.5, 4.3, w - 0.06), V3(0.6, 0.5, 0.2))
		swiatlo(z, ZAR, CF(s * 2.35, 2.75, w), V3(0.6, 0.6, 0.24)) -- uśmiech
		swiatlo(z, ZAR, CF(s * 1.75, 2.25, w), V3(0.7, 0.7, 0.24))
		swiatlo(z, ZAR, CF(s * 0.55, 2, w), V3(0.6, 0.6, 0.24))
		swiatlo(z, ZAR, CF(s * 1.15, 1.75, w), V3(0.65, 0.65, 0.24))
	end
	swiatlo(z, ZAR, CF(0, 3.4, w), V3(0.6, 0.45, 0.24))
end
local function dynki(z, cf0, m0) -- trzy małe dynie bez buziek, 5 × 4
	for i, q in { { 0, 0, 1 }, { 2, -0.9, 0.7 }, { -1.5, -1.3, 0.55 } } do
		local m, cf = q[3] * m0, cf0 * CF(q[1] * m0, 0, q[2] * m0) * KAT(0, i, 0)
		kos(z, "dynia", cf * CF(0, 1 * m, 0), V3(2.6, 2, 1.8) * m)
		kos(z, "dynia", cf * CF(0, 0.97 * m, 0), V3(1.8, 1.9, 2.5) * m)
		kos(z, "lodyga", cf * CF(0.1, 2.3 * m, 0) * KAT(0, 0, 0.3), V3(0.5, 0.9, 0.5) * m)
	end
end

---------------------------------------------------------------- wejście: omszałe nogi z kocią buzią, belka, uszy nad szyldem, latarnie na hakach
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		kostka(z, "kam_d", x, 0.9, 0, 5.4, 1.8, 5.4)
		kostka(z, "omsz", x, 2.4, 0, 4.7, 1.2, 4.7, OMSZ)
		for i = 0, 2 do kostka(z, "kam", x, 4.1 + 2.2 * i, 0, 4, 2.2, 4) end
		for _, e in { -1, 1 } do naprzod(z, "tabkot", CF(x, 3.7, e * 2.06) * KAT(0, if e < 0 then 0 else pi, 0), 0.68) end
		kostka(z, "omsz", x, 9.6, 0, 5.4, 1.2, 5.4, OMSZS)
		-- hak z latarnią na zewnątrz
		kostka(z, "zel", s * 9.6, 9, 0, 2.4, 0.5, 0.6, SPODEM)
		latarnia(z, CF(s * 10.4, 8.9, 0), 0.95)
		-- barki: schodki kamienia z mchem
		kostka(z, "kam", s * 9.6, 11.2, 0, 3, 2.2, 5.2)
		kostka(z, "kam", s * 9.8, 13.3, 0, 3.4, 2.2, 4.8)
		kostka(z, "omsz", s * 9.7, 15.3, 0, 4, 1.9, 5.4, OMSZS)
		kostka(z, "mech", s * 9.9, 16.5, 0.3, 2.4, 0.7, 3)
		zwis(z, s * 9.3, 14.9, -2.75, 2.4)
		zwis(z, s * 5.2, 9.2, 2.72, 1.8)
		zwis(z, s * 11.4, 16, -2.8, 3.4)
		ucho(z, CF(s * 4.7, 16.6, -0.6) * KAT(0, 0, -s * 0.13), 0.82, true)
	end
	for i = 0, 3 do
		local x = -6.15 + 4.1 * i
		kostka(z, "kam", x, 11.2, 0, 4.1, 2.2, 4.4, SPODEM)
		kostka(z, "kam_d", x, 13.3, 0, 4.1, 2.2, 4)
		kostka(z, if i == 1 then "omsz" else "kam", x, 15.5, 0, 4.1, 2.2, 4.4)
	end
end

local function swiatla(z) for _, s in { -1, 1 } do plomyk(z, CF(s * 10.4, 8.9, 0), 0.95) end end -- latarnie bramy: osobny wzór, bo Czesci robi łuk bez warstwy neonu

---------------------------------------------------------------- dwór: 36 × 17, wys. 30, przód w −Z; każde piętro trochę przekrzywione
local WNEKA = { "sc1", "sc2" }
local function bryla(z, cf, w, h, g, sk) -- ściany z desek w obróconym układzie: pola po ok. 4 study
	local function sciana(q, dl) -- q: lewy dół patrzącego
		local n, m = max(1, math.round(dl / 4)), max(1, math.round(h / 4))
		for i = 0, n - 1 do for j = 0, m - 1 do z:obszar(sk or WNEKA[1 + (i + j) % 2], q * CF(dl * ((i + 0.5) / n - 0.5), h * j / m, 0), dl / n, h / m) end end
	end
	sciana(cf * CF(0, 0, -g / 2), w)
	for _, s in { -1, 1 } do sciana(cf * CF(s * w / 2, 0, 0) * KAT(0, -s * pi / 2, 0), g) end
end
local function dach(z, cf, w, g, n, h, zb) -- schodkowy dach: n stopni po h, każdy węższy o zb; najniższy z nawisem
	for i = 0, n - 1 do
		local a, b = w - zb * i, g - zb * i * 0.8
		local ile = max(1, math.round(a / 7))
		for j = 1, ile do kos(z, "dach", cf * CF(a * ((j - 0.5) / ile - 0.5), h * (i + 0.5), 0), V3(a / ile, h, b), if i == 0 then SPODEM else nil) end
	end
end
local function szczyt(z, cf, w, g, n, h) -- trójkątny daszek z przodu: schodki, w środku ściana
	for i = 0, n - 1 do
		local a = w * (1 - i / n)
		for _, s in { -1, 1 } do kos(z, "dach", cf * CF(s * (a / 2 - w / n / 4), h * (i + 0.5), 0), V3(w / n / 2 + 0.9, h + 0.25, g + 1)) end
		if a > w / n then kos(z, "kam_d", cf * CF(0, h * (i + 0.5), 0.2), V3(a - w / n, h, g)) end
	end
	kos(z, "dach", cf * CF(0, h * n + 0.2, 0), V3(1.4, 0.8, g + 1.2))
end
local function wiezyczka(z, cf, w, h, okna) -- wieża z daszkiem jak kapelusz czarownicy; okna: wysokości okien
	bryla(z, cf, w, h, w)
	kos(z, "kam_d", cf * CF(0, 0.7, 0), V3(w + 1, 1.4, w + 1))
	kos(z, "kam", cf * CF(0, h - 0.3, 0), V3(w + 1, 0.9, w + 1), SPODEM)
	for _, y in okna do naprzod(z, "okno", cf * CF(0, y, -w / 2 - 0.06), 0.8, true) end
	local q = cf * CF(0, h + 0.1, 0) * KAT(0, 0, 0.03)
	for i, t in { { 3.6, 0.9 }, { 1.8, 1.4 }, { 0.2, 1.5 }, { -1.5, 1.6 }, { -3, 1.7 } } do
		local a = w + t[1]
		if a < 0.7 then break end
		krag(z, "dach", q * CF(0, t[2] / 2, 0), a, t[2], if i == 1 then SPODEM else nil)
		q *= CF(0, t[2] - 0.05, 0) * KAT(0, 0, 0.05)
	end
	kos(z, "zel", q * CF(0, 0.8, 0), V3(0.4, 1.8, 0.4))
	kos(z, "dynia", q * CF(0, 1.9, 0), V3(0.8, 0.8, 0.8))
end
local function dwor(z)
	z:bryla(function(x, y, w) -- kamienny pagórek
		local e = floor(y / 3)
		local h = if abs(x) > 8 or w < -3 then 1 else 2
		if abs(x) < 2 and w < -3 then h = 1 end
		if e >= h then return nil end
		return if los(floor(x / 2), h, floor(w / 2)) > 0.35 then S.omsz else S.kam
	end, -9, 9, 0, 6, -5, 4, { gladki = true, wzdluz = "x" })
	local Y = 4.4
	for i = 0, 2 do kostka(z, "kam", 0, Y - 0.35 - 0.75 * i, -7.4 - 0.9 * i, 6.4 + i, 0.75, 2, OMSZ) end -- schody
	-- parter
	local A = CF(0, Y, 0.6) * KAT(0, 0, 0.012)
	bryla(z, A, 17, 8, 11)
	kos(z, "kam_d", A * CF(0, 0.5, 0), V3(17.6, 1, 11.6))
	dach(z, A * CF(0, 7.7, 0), 20.5, 14, 2, 1, 2.4)
	-- piętro: przekrzywione w prawo
	local B = A * CF(-0.4, 9.4, 0.5) * KAT(0, 0, -0.045)
	bryla(z, B, 13, 6.4, 9)
	for _, x in { -4.6, 4.6 } do naprzod(z, "okno", B * CF(x, 1.3, -4.56), 0.95, true) end
	dach(z, B * CF(0, 6.1, 0), 16.4, 11.6, 3, 1.05, 3)
	for _, s in { -1, 1 } do uszysko(z, B * CF(s * 5.1, 6.9, -3) * KAT(0, -s * 0.1, -s * 0.14), 0.98) end -- uszy dworu
	-- ganek z wielkim oknem nad drzwiami
	local G = A * CF(0.2, 0, -6) * KAT(0, 0, 0.02)
	bryla(z, G, 7.4, 12, 3.4, "sc1")
	naprzod(z, "drzwi", G * CF(0, 0.2, -1.78), 0.95, true)
	naprzod(z, "okno_d", G * CF(0, 6.7, -1.78), 0.92, true)
	kos(z, "dach", G * CF(0, 6.4, -2.2), V3(7.6, 0.6, 2.2), SPODEM)
	szczyt(z, G * CF(0, 12, 0), 9.6, 3.6, 4, 1.25)
	-- skrzydła
	for _, s in { -1, 1 } do
		local W = CF(s * 11, Y - 0.6, -1) * KAT(0, 0, -s * 0.03)
		bryla(z, W, 6.4, 6.4, 8, "sc2")
		naprzod(z, if s > 0 then "okno_d" else "okno", W * CF(0, 0.7, -4.06), if s > 0 then 0.84 else 1.1, true)
		szczyt(z, W * CF(0, 6.4, 0), 8.4, 8, 4, 1.2)
	end
	wiezyczka(z, CF(-15.2, 1.6, 1.4) * KAT(0, 0, 0.05), 4.8, 18.5, { 2.4, 13.2 })
	wiezyczka(z, CF(15.6, 1.6, 0) * KAT(0, 0, -0.06), 4.2, 11, { 6 })
	-- komin i mech
	kos(z, "kam", B * CF(-2.4, 11, 2) * KAT(0, 0, 0.12), V3(1.8, 4.6, 1.8))
	kos(z, "omsz", B * CF(-2.7, 13.5, 2) * KAT(0, 0, 0.12), V3(2.4, 0.9, 2.4), OMSZ)
	for _, q in { { -7.6, 0, -8.6, 1.5 }, { 7.4, 0, -8.8, 1.3 }, { 13.4, 1.6, -6.4, 1.3 }, { -12.4, 1.6, -6.6, 1.4 }, { -4.2, 3.8, -5.6, 1 }, { 5, 3.8, -5.6, 1.1 } } do kepka(z, CF(q[1], q[2], q[3]) * KAT(0, q[1], 0), q[4]) end
	for _, q in { { -7.4, 8.9, -6.6 }, { 6.2, 8.7, -6.6 }, { 9.8, 8.4, -5.4 } } do zwis(z, q[1], Y + q[2] - 0.6, q[3], 1.6) end
end

---------------------------------------------------------------- drzewo: pień i gałęzie z klocków, każda kończy się zakrętasem
local function galaz(z, cf, w, ile, dl, zgiecie, kreci) -- idzie w +Y i skręca wokół Z; oddaje miejsce, w którym zaczyna się zakrętas
	local hak
	for i = 1, ile do
		kos(z, "kora", cf * CF(0, dl / 2, 0), V3(w, dl + w * 0.3, w))
		local k = if i > ile - kreci then 0.62 else zgiecie
		cf *= CF(0, dl, 0) * KAT(0.03 * sin(i * 2), 0, k)
		if i == ile - kreci then hak = cf end
		w = max(0.6, w * (if i > ile - kreci then 0.9 else 0.88))
		if i > ile - kreci then dl *= 0.93 end
	end
	return hak or cf
end
local function drzewo1(z) -- wielkie, z latarnią, wys. 25
	for i = 0, 4 do kos(z, "kora", KAT(0, i * 1.26 + 0.3, 0) * CF(0, 0.8, -2.6) * KAT(-0.45, 0, 0), V3(1.8, 2, 4)) end -- korzenie
	local cf, w = CF(0, 0, 0) * KAT(0, 0, 0.14), 4.4
	for i = 1, 5 do
		kos(z, "kora", cf * CF(0, 1.4, 0), V3(w, 3.3, w * 0.9))
		cf *= CF(0, 2.6, 0) * KAT(0, 0.12, if i < 3 then -0.12 else 0.03)
		w *= 0.9
	end
	local L = galaz(z, cf * CF(1, -1.2, 0) * KAT(0, 0, -0.95), 2, 11, 1.9, 0.02, 5) -- w prawo, w poziomie: tu wisi latarnia
	local hak = CF((L * CF(0, -1.6, 0)).Position - V3(0, 0.6, 0))
	latarnia(z, hak, 1.15)
	plomyk(z, hak, 1.15)
	galaz(z, cf * CF(-0.8, -2, 0) * KAT(0, 0.3, 0.85), 1.9, 10, 1.7, -0.13, 0)
	galaz(z, cf * CF(-0.4, -0.3, 0) * KAT(0, 0, 0.4), 2.1, 13, 1.75, -0.02, 7)
	galaz(z, cf * CF(0.4, -0.4, 0) * KAT(0, -0.5, -0.3), 1.8, 12, 1.65, 0.05, 6)
	galaz(z, cf * CF(0, -2.6, 0.4) * KAT(0.7, 0.4, 0.5), 1.4, 9, 1.4, 0.1, 4)
	kepka(z, CF(2.6, 0, -2.4), 1.2)
	kos(z, "mech", CF(-1.4, 5.4, -1.9), V3(1.8, 1, 0.8)) kos(z, "mech", CF(-1.8, 4.6, -1.9), V3(0.7, 1.2, 0.7))
end
local function drzewo2(z) -- mniejsze, rozłożyste, wys. 13
	for i = 0, 2 do kos(z, "kora", KAT(0, i * 2.1, 0) * CF(0, 0.5, -1.4) * KAT(-0.45, 0, 0), V3(1.2, 1.3, 2.6)) end
	local cf, w = CF() * KAT(0, 0, -0.16), 2.6
	for i = 1, 3 do
		kos(z, "kora", cf * CF(0, 1.2, 0), V3(w, 2.8, w * 0.9))
		cf *= CF(0, 2.2, 0) * KAT(0, 0.2, 0.12)
		w *= 0.88
	end
	galaz(z, cf * CF(0.4, -0.8, 0) * KAT(0, 0, -0.9), 1.3, 9, 1.25, 0.06, 4)
	galaz(z, cf * CF(-0.4, -0.8, 0) * KAT(0, pi - 0.3, -0.85), 1.3, 9, 1.25, 0.08, 4)
	galaz(z, cf * KAT(0, 0.8, 0.12), 1.4, 9, 1.2, -0.04, 5)
end

---------------------------------------------------------------- nagrobki, krypta, duszki, nietoperz
local function nagrobek(z, i) -- przód w −Z, 5 × 7
	kostka(z, "kam_d", 0, 0.4, 0, 5.4, 0.8, 3, OMSZ)
	kostka(z, "nagr", 0, 2.9, 0, 4.2, 4.2, 1.5)
	if i == 1 then -- zaokrąglony
		kostka(z, "nagr", 0, 5.4, 0, 3.4, 0.8, 1.5)
		kostka(z, "nagr", 0, 6.1, 0, 2.2, 0.6, 1.5)
	else -- z uszami
		for _, s in { -1, 1 } do kostka(z, "nagr", s * 1.45, 5.4, 0, 1.3, 0.9, 1.4) kostka(z, "nagr", s * 1.7, 6.2, 0, 0.7, 0.8, 1.2) end
	end
	naprzod(z, "lapa", CF(0, 1.9, -0.79), 1)
	kepka(z, CF(1.9, 0, -1.3), 0.7)
	kostka(z, "mech", -1.6, 4.9, -0.1, 1.4, 0.5, 1.7)
	kostka(z, "mech", -1.9, 4.2, -0.75, 0.6, 1.1, 0.4)
end
local function krypta(z) -- domek z łapką i kocimi uszami, przód w −Z, 11 × 9, wys. 13
	kostka(z, "kam_d", 0, 0.7, 0, 11.6, 1.4, 9.6, OMSZ)
	for i = 0, 2 do kostka(z, if i == 1 then "kam" else "kam_d", 0, 2.5 + 2.25 * i, 0.4, 8.6, 2.25, 7.4) end
	for _, s in { -1, 1 } do for i = 0, 2 do kostka(z, "nagr", s * 3.9, 2.5 + 2.25 * i, -3.6, 1.5, 2.25, 1.5) end end
	naprzod(z, "drzwi", CF(0, 1.5, -3.36), 0.98, true)
	kostka(z, "omsz", 0, 8.8, 0, 11, 1.5, 9.4, OMSZS)
	kostka(z, "kam", 0, 10, 0, 8.4, 1, 7.4)
	for _, s in { -1, 1 } do ucho(z, CF(s * 3, 9.5, -2.8) * KAT(0, 0, -s * 0.12), 0.62) end
	zwis(z, -3.4, 8.4, -4.8, 2)
	zwis(z, 4.4, 8.4, -4.8, 1.4)
end
local function duch(z, n) -- duszek-kotek: przód w −Z, 6 × 7, środek głowy w zerze
	kostka(z, "duch", 0, 0, 0, 4.8, 3.9, 3.8, { przod = "duch" .. n, spod = true })
	for _, s in { -1, 1 } do
		kostka(z, "duch", s * 1.6, 2.4, 0.1, 1.3, 1, 1)
		kostka(z, "duch", s * 1.75, 3.1, 0.1, 0.7, 0.6, 0.8)
		kostka(z, "roz", s * 1.6, 2.35, -0.45, 0.6, 0.6, 0.2)
		kos(z, "duch", CF(s * 2.9, -1.1, -0.6) * KAT(0, 0, s * 0.7), V3(1.9, 0.9, 0.9), SPODEM) -- łapki
	end
	kostka(z, "duch", 0, -2.5, 0.3, 3.9, 1.3, 3, SPODEM)
	for i, q in { { -1.4, 1.2 }, { 0, 1.9 }, { 1.3, 1 } } do kostka(z, "duch", q[1], -3 - q[2] / 2, 0.3 + 0.3 * (i % 2), 1, q[2], 1.6, SPODEM) end
	local cf = CF(1.4, -2.2, 1.8) * KAT(0, -0.5, -1.1) -- ogon z zakrętasem
	for i = 1, 6 do
		kos(z, "duch", cf * CF(0, 0.45, 0), V3(0.7, 1.1, 0.7), SPODEM)
		cf *= CF(0, 0.85, 0) * KAT(0, 0, if i < 3 then 0.35 else 0.6)
	end
end
local function nietoperz(z) -- kot-nietoperz, rozpiętość 6, przód w −Z
	kostka(z, "dach", 0, 0, 0, 1.5, 1.3, 1.5, SPODEM)
	for _, s in { -1, 1 } do
		kostka(z, "dach", s * 0.5, 0.9, 0, 0.45, 0.6, 0.4)
		kostka(z, "limon", s * 0.35, 0.1, -0.78, 0.35, 0.35, 0.1)
		kos(z, "zel", CF(s * 1.6, 0.3, 0) * KAT(0, 0, s * 0.35), V3(1.9, 0.3, 1.3), SPODEM)
		kos(z, "zel", CF(s * 2.9, 0.4, 0.2) * KAT(0, 0, -s * 0.35), V3(1.3, 0.25, 0.8), SPODEM)
	end
end

---------------------------------------------------------------- kulisy za trybunami: trzy kawałki 36 × 28 studów z ciosów, za trybuną (−X) nisko, przy ścianie (+X) wyżej
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 4, -1, 5.6, 4 }, { -3, 4, 2.6, 2 } },
	{ { 5.5, 2, 4.8, 3 }, { -1.6, -3.6, 3.4, 2 } },
	{ { 6.5, -4, 4.4, 4 }, { 0.6, 3.6, 3, 2 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do
		local r = max(abs(x - q[1]), abs(z - q[2]), 0.72 * (abs(x - q[1]) + abs(z - q[2]))) + 0.5 * sin(floor(x) * 2.1 + floor(z) * 1.3 + i)
		h = max(h, floor(q[4] * min(1, 1.5 * (1 - r / q[3])) + 0.75))
	end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		if e >= n then return nil end
		if e == n - 1 then return if los(floor(x / 3), i, floor(w / 3)) > 0.45 then S.omsz else S.kam end
		return if e == 0 then S.kam_d else S.kam
	end, -9, 9, 0, 12, -7, 7, { gladki = true })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z
local SLUPY = { 5, 8, 6, 9, 11, 8, 6, 7, 10, 6 }
local function skalki(z) -- poszarpana linia kamieni za ścianą: 20 pól × 2, wys. 25 (na mapie w skali)
	z:bryla(function(x, y, w)
		local i, e = floor(x) + 6, floor(y / 3)
		local h = SLUPY[i] - (if w < 0 then 3 + i % 3 else 0)
		if e >= h then return nil end
		return if e == h - 1 and i % 3 ~= 0 then S.omsz_d elseif e < h - 3 then S.dal else S.kam_d
	end, -5, 5, 0, 33, -1, 1, { gladki = true, maks = 2 })
end

---------------------------------------------------------------- niebo: księżyc i chmury z pikseli na kuli o promieniu 520, przodem do boiska
local function naNiebie(a, e, r) return KAT(0, a, 0) * KAT(e, 0, 0) * CF(0, 0, -r) * KAT(0, pi, 0) end -- a rośnie w lewo, e nad horyzont
local function luna(z) z:obraz("luna", naNiebie(0.2, 0.034, 520), { skala = 6.6 }) end
local function chmurki(z)
	for i, q in { -- kąt, wysokość, wzór, skala
		{ 0.52, 0.085, 1, 6 }, { -0.10, 0.108, 2, 5 }, { -0.44, 0.09, 1, 6.6 }, { -0.80, 0.06, 2, 7 }, { 0.92, 0.055, 2, 7 }, { 1.35, 0.08, 1, 7 }, { -1.25, 0.09, 1, 7 },
		{ 1.9, 0.06, 2, 7 }, { 2.4, 0.09, 1, 7 }, { 2.95, 0.07, 2, 7 }, { -2.7, 0.10, 1, 7 }, { -2.2, 0.06, 2, 7 }, { -1.7, 0.10, 1, 7 }, { 0.16, 0.17, 1, 7 }, { -0.3, 0.2, 2, 8 }, { 0.7, 0.2, 2, 8 },
	} do z:obraz("obl" .. q[3], naNiebie(q[1], q[2], 510 - i), { skala = q[4] }) end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local function o(dol, wys, rozrzut) return { cien = { dol, 1, wys }, rozrzut = rozrzut or 0.03 } end
	local function n(dol, wys) return { cien = { dol, 1, wys }, barwy = NEON } end
	b("swiatla", swiatla, n(1, 1))
	b("dwor", dwor, n(0.86, 8))
	b("dynia", dynia, n(0.84, 4))
	b("dynki", function(z) dynki(z, CF(), 1) end, o(0.84, 2))
	b("drzewo1", drzewo1, n(0.8, 9))
	b("drzewo2", drzewo2, o(0.8, 6))
	for i = 1, 2 do b("nagrobek" .. i, function(z) nagrobek(z, i) end, o(0.84, 3)) end
	b("krypta", krypta, n(0.84, 5))
	for i = 1, 2 do b("duch" .. i, function(z) duch(z, i) end, { cien = { 1, 1, 1 }, dno = true }) end
	b("nietoperz", nietoperz, { cien = { 1, 1, 1 }, dno = true })
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, o(0.84, 7, 0.05)) end
	b("skalki", skalki, o(0.86, 14, 0.06))
	b("luna", luna, { cien = { 1, 1, 1 }, zGory = true })
	b("chmurki", chmurki, { cien = { 1, 1, 1 }, zGory = true })
	b("rzadek", function(z) -- kępy mchu i dynki między płotem a trybuną, jeden kawałek na stronę
		for i = 0, 7 do
			local cf = CF(0, 0, (T(1) - T(0)) * (-33.6 + i * 9.6) + 2 * los(i, 1, 3)) * KAT(0, i, 0)
			if i % 3 == 1 then dynki(z, cf, 0.42) else kepka(z, cf, 0.62) end
		end
	end, o(0.86, 1.6, 0))
end
local WD1, WD2, WDY, WNA, WKR = { 2.4, 12, 8, 24 }, { 1.6, 6, 5, 12 }, { 4, 6.4, 1.6, 8.4 }, { 2.4, 4, 2, 6.6 }, { 5.4, 9, 4.6, 13 } -- zasłony: drzewa, dynia, nagrobek, krypta
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function dyn(x, z, sk, kat, y) daj("dynia", x, z, { sk = sk, kat = kat, y = y, cien = if y then nil else 4, wys = WDY }) end
	local function nag(i, x, z, sk, kat, y) daj("nagrobek" .. i, x, z, { sk = sk, kat = kat, y = y, cien = if y then nil else 2.4, wys = WNA }) end
	local function drz(i, x, z, sk, kat, y) daj("drzewo" .. i, x, z, { sk = sk, kat = kat, y = y, cien = if y then nil else 4, wys = if i == 1 then WD1 else WD2 }) end

	for _, x in { -1, 1 } do -- światła wejścia: znikają z drogi kamery razem z bramą
		local x0, z0 = x * c.LD.PRZEJSCIE.x, c.LD.KROK + c.LD.PRZEJSCIE.luk
		Swiat.zaslona(k.daj("swiatla", CF(x0, 0, z0) * KAT(0, pi, 0)).cz, { { V3(x0 - 12, -1, z0 - 2.6 + zl), V3(x0 + 12, 20, z0 + 2.6 + zl) } })
	end

	-- DWÓR w prawym dalekim rogu
	local X, Z = 52.6, -43.4
	Swiat.zaslona(k.daj("dwor", CF(X, 0, Z) * KAT(0, pi - 0.14, 0)).cz, { { V3(X - 18, 0, Z - 9 + zl), V3(X + 18, 14, Z + 9 + zl) }, { V3(X - 10, 14, Z - 6 + zl), V3(X + 10, 30, Z + 7 + zl) } })
	c.cien(X, Z, 16, 7, 5, 0.36)
	dyn(37.5, -30.6, 0.5, pi - 0.3)
	nag(2, 67.5, -29, 0.95, pi - 0.5)

	-- cmentarzyk w lewym dalekim rogu: wielkie drzewo, krypta, nagrobki
	drz(1, -61, -44, 1.08, pi + 0.15)
	daj("krypta", -45, -45, { kat = pi + 0.35, cien = 6, wys = WKR })
	nag(1, -36.6, -40.5, 1, pi + 0.3)
	nag(2, -54, -34, 1.05, pi + 0.45)
	nag(1, -65.5, -30, 1, pi + 0.7)
	dyn(-42, -30.4, 0.62, pi + 0.35)

	-- kulisy, a na nich drzewa, dynie i nagrobki (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * 60, C.taras(q[3]), 9, 11, 5, 0.26)
	end
	for _, q in { -- kawałek, x, z, wzór, skala
		{ 1, 4, -1, "dynia", 1.15 }, { 1, 7.4, 4.6, "drzewo2", 1.2 }, { 1, -3, 4, "nagrobek1", 0.95 }, { 1, -3.6, -4.2, "nagrobek2", 0.9 },
		{ 2, 5.5, 2, "drzewo1", 0.92 }, { 2, -1.6, -3.6, "nagrobek2", 1 }, { 2, -3.4, 4, "nagrobek1", 1 },
		{ 3, 6.5, -4, "dynia", 1.2 }, { 3, 0.6, 3.6, "nagrobek2", 1 }, { 3, 7.6, 4.6, "drzewo2", 1.1 },
		{ 4, 5.5, 2, "drzewo2", 1.35 }, { 4, -1.6, -3.6, "nagrobek1", 1 }, { 4, -3.4, 4, "nagrobek2", 1 },
		{ 5, 4, -1, "dynia", 1.15 }, { 5, 7.4, 4.6, "drzewo1", 0.85 }, { 5, -3, 4, "nagrobek1", 0.95 }, { 5, -3.6, -4.2, "nagrobek2", 0.9 },
		{ 6, 6.5, -4, "drzewo2", 1.2 }, { 6, 0.6, 3.6, "dynia", 0.95 }, { 6, 7.6, 4.6, "nagrobek1", 1 },
	} do
		local s = TARASY[q[1]][1]
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		local kat = s * (pi / 2 + 0.55) -- przodem do boiska i trochę do gracza
		if q[4] == "dynia" then dyn(x, z, q[5], kat, y)
		elseif string.sub(q[4], 1, 6) == "drzewo" then drz(tonumber(string.sub(q[4], 7)), x, z, q[5], if s > 0 then pi else 0.3, y)
		else nag(tonumber(string.sub(q[4], 9)), x, z, q[5], kat, y) end
	end

	for _, x in { -1, 1 } do
		-- przy wejściu: słup z latarnią, dynie, nagrobek
		daj("wieza", x * (34.4 + DX), 61 + DZ, { sk = 0.84, kat = pi, cien = 3.6, wys = { 3, 10, 2.8, 17 } })
		dyn(x * 47, 63 + DZ, 0.78, pi - x * 0.35)
		nag(if x > 0 then 1 else 2, x * 54.6, 65 + DZ, 1.05, pi - x * 0.4)
		daj("dynki", x * (30.4 + DX), 67.6 + DZ, { sk = 1, kat = x, cien = 2, male = true })
		drz(2, x * 65, 64 + DZ, 1.25, if x > 0 then pi + 0.7 else -0.7)
		-- przy przejściu i wzdłuż płotu: tylko niskie
		daj("dynki", x * 31.4, -47.6, { sk = 0.8, kat = 2 * x, cien = 1.6, male = true })
		daj("rzadek", x * (28.95 + DX), T(12), { kat = if x > 0 then 0 else pi, male = true })
	end

	-- za ścianami: poszarpane skały, dalej pagórki
	for i, q in { { 90, -36, 1.5 }, { 95, 6, 1.75 }, { 91, 44, 1.55 }, { 94, 74, 1.4 } } do
		for _, x in { -1, 1 } do k.daj("skalki", CF(x * q[1], -4, q[2] + 4 * x) * KAT(0, x * (pi / 2 + 0.12), 0), V3(1.35, 0.72 + 0.12 * ((i + (if x > 0 then 1 else 0)) % 2), 1) * q[3]) end
	end
	local P = { "dal", "omsz_d" }
	c.C.pagorki(c, { { -146, -20, 50, 20, P }, { 150, 30, 54, 22, P }, { -142, 70, 50, 17, P }, { 144, -58, 46, 18, P } })

	-- duszki-kotki unoszą się nad kulisami i dworem, a gdy gracz jest blisko, kołyszą się i zerkają na boki
	for i, q in { { -50, 16, -22, 1, 0.45 }, { 53.4, 16, 0, 1, -0.5 }, { -54, 18.5, 34, 1, 0.7 }, { 53, 18, 36, 1, -0.8 }, { -40, 19, -44, 0.9, 0.2 } } do
		local function lot(t)
			return CF(q[1] + 1.4 * sin(t * 0.37 + i * 2), q[2] + 0.9 * sin(t * 0.9 + i * 1.7), q[3] + 2.4 * sin(t * 0.29 + i)) * KAT(0, pi + q[5] + 0.3 * sin(t * 0.5 + i), 0.09 * sin(t * 0.8 + i))
		end
		c.rusza(k.daj("duch" .. (i % 2 + 1), lot(0), q[4]), lot)
	end
	for i = 1, 3 do -- nietoperze krążą nad dachem dworu
		local function lot(t)
			local a = 0.55 * t + 2.1 * i
			return CF(X + 13 * cos(a), 24 + 1.5 * i + 1.1 * sin(t * 2.3 + i), Z + 2 + 6 * sin(a)) * KAT(0, pi - a, 0) * KAT(0, 0, 0.3 * sin(t * 7 + i))
		end
		c.rusza(k.daj("nietoperz", lot(0), 0.95), lot)
	end

	-- niebo tylko na tym pasie: na OLYMPUS jest dzień, a DRAGON SHRINE ma swój zachód słońca
	for _, n in { "luna", "chmurki" } do Swiat.drobne(k.daj(n, CF()).cz, zl + 41, 56) end -- w połowie gasną pod oboma łukami, razem ze zmianą barwy nieba
	local barwy = c.s.barwy -- światła nie gasną w nastroju „noc”
	for i = #barwy, 1, -1 do if barwy[i].p.Material == Enum.Material.Neon then table.remove(barwy, i) end end
end
return st
