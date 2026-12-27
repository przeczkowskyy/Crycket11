--!optimize 2
-- PAS 11, DRAGON SHRINE Z KLOCKÓW: ostatni pas i koniec świata. Z daleka poznaje się go po jadeitowym smoku, który owija się wokół najwyższej pagody i zagląda na boisko.
-- Wejście to dwie czerwone bramy z ceramicznym dachem i kamiennymi lwami-kotami po bokach. Za trybunami wiszą sznury lampionów i kwitną wiśnie, w rogach z klifów z pagodami spadają wodospady,
-- a za smokiem nad mglistymi wzgórzami wschodzi słońce. Rządzi czerwień, jadeit i złoto; róż jest tylko w kwiatach i na niebie.
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local ATLAS = require(script.Parent.Parent:WaitForChild("MieszankaAtlasSmocza"))
-- ZASTĘPCZE: assets/processed/Crycket11/C11AMixSmocza.png, C11AMixSmoczaPapier.png, C11AMixSmoczaNoc.png (nazwy zamienia na numery narzedzia/wgraj_obrazki.py --wgraj)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(ATLAS, "rbxassetid://98910429330861", "rbxassetid://126918356338689", "rbxassetid://84679305933744")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local PRZOD = pi -- rzeczy z przodem w −Z obrócone do gracza
local SPOD = RGB(120, 108, 150)

---------------------------------------------------------------- klocki
local POLA = {}
local function pole(skora, dl, wys) -- pole skóry dla ścianki dl × wys; gdy atlas go nie ma, najbliższe podobne
	local n = skora .. (if dl > 3 then "_4" else "_2") .. (if wys < 1.1 then "p" else "b")
	if not POLA[n] then
		for _, k in { string.sub(n, -3), if dl > 3 then "_2" .. string.sub(n, -1) else "_4" .. string.sub(n, -1), "_2b", "_4b", "_2p", "_4p" } do
			if ATLAS.o["s_" .. skora .. k] then
				POLA[n] = "s_" .. skora .. k
				break
			end
		end
	end
	return POLA[n]
end
-- klocek obrócony dowolnie, po jednym polu skóry na ok. 9 studów ścianki: 10 trójkątów, ze spodem 12; bez = "tyl": tego boku nie widać
local function kos(z, skora, cf, r, spod, bez)
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	local nx, nz = max(1, floor(r.X / 9 + 0.5)), max(1, floor(r.Z / 9 + 0.5))
	local dx, dz = r.X / nx, r.Z / nz
	local n, m = pole(skora, dx, r.Y), pole(skora, dz, r.Y)
	for i = 1, nx do
		local q = -x + dx * (i - 0.5)
		z:obszar(n, cf * CF(q, -y, -w), dx, r.Y)
		if bez ~= "tyl" then z:obszar(n, cf * CF(q, -y, w) * KAT(0, pi, 0), dx, r.Y) end
	end
	for _, s in { -1, 1 } do for i = 1, nz do z:obszar(m, cf * CF(s * x, -y, -w + dz * (i - 0.5)) * KAT(0, -s * pi / 2, 0), dz, r.Y) end end
	local g = pole(skora, dx, r.Z)
	for i = 1, nx do
		local q = -x + dx * (i - 0.5)
		z:obszar(g, cf * CF(q, y, -w) * KAT(pi / 2, 0, 0), dx, r.Z)
		if spod then z:obszar(g, cf * CF(q, -y, w) * KAT(-pi / 2, 0, 0), dx, r.Z, SPOD) end
	end
end
local function kostka(z, skora, x, y, w, a, h, b, spod, bez) kos(z, skora, CF(x, y, w), V3(a, h, b), spod, bez) end

---------------------------------------------------------------- dach, pagoda, lampion
-- dach z ceramicznych stopni: w × d to okap, dół na y; rogi zadarte, ze złotymi klockami; szczyt = kalenica
local function dach(z, x, y, q, w, d, szczyt, bez)
	kostka(z, "bordo", x, y + 0.25, q, w - 1.6, 0.6, d - 1.6, true, bez)
	kostka(z, "zloto", x, y + 0.66, q, w - 0.5, 0.36, d - 0.5, true, bez)
	kostka(z, "dach", x, y + 1.2, q, w, 0.9, d, nil, bez)
	kostka(z, "dach", x, y + 1.95, q, w - 2.6, 0.85, d - 2.6, nil, bez)
	for _, s in { -1, 1 } do
		for _, e in { -1, 1 } do
			if bez and e > 0 then continue end
			kostka(z, "dach", x + s * (w / 2 - 0.25), y + 1.85, q + e * (d / 2 - 0.25), 1.9, 0.9, 1.9)
			kostka(z, "zloto", x + s * (w / 2 + 0.65), y + 2.35, q + e * (d / 2 + 0.65), 1.2, 1.5, 1.2, true)
		end
	end
	if not szczyt then return end
	kostka(z, "dach", x, y + 2.75, q, w - 5.4, 0.9, max(2, d - 5.4), nil, bez)
	kostka(z, "zloto", x, y + 3.5, q, w - 6, 0.7, 1.5)
	for _, s in { -1, 1 } do kostka(z, "zloto", x + s * (w / 2 - 3.1), y + 4, q, 1.1, 1.7, 1.7) end
end
local WYS, PIETRO = 2.8, 4.7 -- wysokość ścian; o ile wyżej stoi następne piętro
local function pietro(z, x, y, q, w, d, drzwi, bez) -- ściany z oświetlonych przęseł po 4 study; w, d: wielokrotności 4
	kostka(z, "kamien", x, y + 0.05, q, w + 1.4, 0.5, d + 1.4, nil, bez)
	for i = 1, w / 4 do
		local u = x - w / 2 + 4 * i - 2
		if not (drzwi and abs(u - x) < 4) then z:obszar("okno", CF(u, y, q - d / 2), 4, WYS) end
		if not bez then z:obszar("okno", CF(u, y, q + d / 2) * KAT(0, pi, 0), 4, WYS) end
	end
	if drzwi then z:obszar("drzwi", CF(x, y, q - d / 2 - 0.1), 8, WYS) end
	for _, s in { -1, 1 } do for i = 1, d / 4 do z:obszar("okno", CF(x + s * w / 2, y, q - d / 2 + 4 * i - 2) * KAT(0, -s * pi / 2, 0), 4, WYS) end end
end
local function pagoda(z, x, y, q, pietra, drzwi, bez) -- pietra: { szer., głęb., okap } od dołu
	for i, p in pietra do
		local h = y + PIETRO * (i - 1)
		pietro(z, x, h, q, p[1], p[2], drzwi and i == 1, bez)
		dach(z, x, h + WYS, q, p[1] + p[3], p[2] + p[3], i == #pietra, bez)
	end
end
local function lampion(z, x, y, q, m) -- wisi z punktu (x, y, q): razem 4.3 m w dół
	kostka(z, "ciemny", x, y - 0.35 * m, q, 0.3 * m, 0.7 * m, 0.3 * m)
	kostka(z, "ciemny", x, y - 0.8 * m, q, 1.3 * m, 0.4 * m, 1.3 * m)
	kostka(z, "lampion", x, y - 2 * m, q, 1.9 * m, 2.2 * m, 1.9 * m, true)
	kostka(z, "lampion", x, y - 2 * m, q, 2.7 * m, 1.5 * m, 1.8 * m, true)
	kostka(z, "lampion", x, y - 2 * m, q, 1.8 * m, 1.5 * m, 2.7 * m, true)
	kostka(z, "ciemny", x, y - 3.2 * m, q, 1.2 * m, 0.35 * m, 1.2 * m)
	kostka(z, "czerw", x, y - 3.85 * m, q, 0.5 * m, 1 * m, 0.5 * m)
end

local STAWY = { { 16, -55, 6, 2.6 }, { 50, -51, 7.5, 5 } } -- pod wodospadami: |x|, z, promienie
local st = {
	Mi = Mi, ziemia = RGB(128, 160, 84), cien = RGB(30, 66, 48), linie = RGB(255, 253, 240), biel = S.biel, flaga = S.czerw,
	odmiany = { bruk = { "bruk1", "bruk1", "bruk1", "bruk2" }, darn = { "darn1", "darn1", "darn1", "darn2" }, staw = { "staw" } },
	trybuna = { S.kamien2, S.kamien },
	sciezka = { S.czerw, S.czerw }, szyld = { y = 12.9, z = -2.75, m = 0.27, szer = 20.4, rama = S.zloto, rama2 = S.zloto, tlo = S.bordo },
}
function st.pole(x, z) -- przy boisku liliowy bruk, dalej mech; brzeg schodkowy
	for _, q in STAWY do if ((abs(x) - q[1]) / q[3]) ^ 2 + ((z - q[2]) / q[4]) ^ 2 < 1 then return "staw" end end
	return if abs(x) < 41 + DX + 2 * floor(3 * los(floor(z / 4), if x > 0 then 1 else 2, 5)) and z > -58 then "bruk" else "darn"
end
function st.slupek(z, q, i) -- czerwony słupek ze złotą czapką
	kostka(z, "czerw", 0, 0.95, q, 1, 1.9, 1)
	kostka(z, "zloto", 0, 2.1, q, 1.25, 0.65, 1.25)
end
function st.przeslo(z, q, dl)
	kostka(z, "czerw", 0, 1.5, q, 0.5, 0.5, dl - 0.9)
	kostka(z, "bordo", 0, 0.7, q, 0.4, 0.45, dl - 0.9)
end

---------------------------------------------------------------- ściana: czerwony mur pod daszkiem; na granicy pasów latarnia z dachem
function st.mur(z, i)
	kostka(z, "kamien", 0, 1.1, 1, 18, 2.2, 2.6)
	for y = 0, 1 do kostka(z, "czerw", 0, 3.7 + 3 * y, 1, 18, 3, 1.8) end
	for _, x in { -8, 8 } do kostka(z, "bordo", x, 5.2, 1, 1.4, 6, 2.4) end
	kostka(z, "zloto", 0, 8.4, 1, 18, 0.5, 2.6)
	kostka(z, "dach", 0, 9.1, 1, 18, 0.9, 4.6, true)
	kostka(z, "dach", 0, 9.9, 1, 18, 0.8, 2.8)
	kostka(z, "stare", 0, 10.55, 1, 18, 0.6, 1.2)
	if i == 2 then for _, x in { -3.4, 3.4 } do z:obszar("krata", CF(x, 2.6, 0.06), 3.1, 5.3) end else z:obszar("lapa", CF(0, 2.9, 0.06), 5.2, 4.3) end
end
function st.wieza(z) -- wys. 19
	kostka(z, "kamien2", 0, 0.7, 0, 5.4, 1.4, 5.4)
	kostka(z, "stare", 0, 1.8, 0, 4, 0.8, 4)
	for y = 0, 2 do kostka(z, "czerw", 0, 3.6 + 2.9 * y, 0, 2.8, 2.9, 2.8) end
	kostka(z, "zloto", 0, 10.9, 0, 4.2, 0.6, 4.2, true)
	kostka(z, "zar", 0, 12.4, 0, 2.9, 2.6, 2.9)
	for _, x in { -1, 1 } do for _, q in { -1, 1 } do kostka(z, "czerw", x * 1.6, 12.4, q * 1.6, 0.6, 2.6, 0.6) end end
	dach(z, 0, 13.6, 0, 7.4, 7.4)
	kostka(z, "dach", 0, 16.4, 0, 2.8, 1, 2.8)
	kostka(z, "zloto", 0, 17.6, 0, 1.2, 1.6, 1.2)
end

---------------------------------------------------------------- wejście: dwie nogi z kratą, belka z medalionami, szeroki dach, lampiony
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		kostka(z, "kamien2", x, 0.55, 0, 5.8, 1.1, 5.8)
		kostka(z, "zloto", x, 1.65, 0, 5.1, 1.2, 5.1)
		for y = 0, 1 do kostka(z, "czerw", x, 3.9 + 3.3 * y, 0, 4.1, 3.3, 4.1) end
		for _, q in { 0, pi } do z:obszar("krata", CF(x, 0, 0) * KAT(0, q, 0) * CF(0, 2.7, -2.1), 3, 5.2) end
		kostka(z, "bordo", x, 9.1, 0, 5.4, 1.1, 5.4, true)
		for _, q in { 0, pi } do z:obszar("medal", CF(s * 10.35, 0, 0) * KAT(0, q, 0) * CF(0, 10.4, -2.36), 2.4, 2.4) end
		lampion(z, s * 12.9, 13.7, -0.6, 1.1)
	end
	for y = 0, 1 do kostka(z, "bordo", 0, 10.75 + 2.2 * y, 0, 23.4, 2.2, 4.6, y == 0) end
	dach(z, 0, 14.2, 0, 27.4, 8.4)
	kostka(z, "dach", 0, 17, 0, 22, 0.9, 3.4)
	kostka(z, "zloto", 0, 17.8, 0, 21, 0.8, 1.6)
	for _, s in { -1, 1 } do
		kostka(z, "zloto", s * 10.4, 18.5, 0, 1.3, 2.2, 2)
		kostka(z, "zloto", s * 11.5, 19.2, 0, 1.1, 0.9, 1.6)
	end
	kostka(z, "zloto", 0, 18.9, 0, 3.6, 1.5, 1.6)
	for _, q in { 0, pi } do z:obszar("medal", KAT(0, q, 0) * CF(0, 17.2, -1.72), 2.6, 2.6) end
end

---------------------------------------------------------------- smok: tułów z klocków wzdłuż krzywej, po dwa na krzyż; punkty tak, jak widzi je gracz: x w prawo, z do niego
local TULOW = { -- x, y, z, grubość, grzbiet (x, y, z)
	{ -20, 6.4, 3, 0.8, 0, 1, 0 }, { -22.5, 3.4, 7.5, 1.5, 0, 1, 0 }, { -19, 1.9, 11, 2.8, 0, 1, 0 }, { -12, 2.4, 12.2, 4, 0, 1, 0 }, { -4, 4.1, 12.4, 4.9, 0, 1, 0.2 }, { 4.5, 6.4, 12, 5.2, 0, 1, 0.2 },
	{ 12, 8.4, 8.5, 5.2, 0, 1, 0 }, { 15.6, 9.2, 1, 5.1, 0, 1, 0 }, { 11, 9, -8, 5, 0, 1, 0 }, { 2, 8, -10, 4.8, 0, 1, 0 },
}
local SZYJA = {
	{ 5, 6.4, -9.5, 4.8, 0, -1, 0 }, { 14, 4.6, -7.5, 5.1, 0.2, -1, 0 }, { 22, 4.6, -4, 5.2, 0.8, -0.8, 0 }, { 26.8, 7.6, -1, 5, 1, 0, 0 }, { 26.8, 11.4, 1.4, 4.7, 1, 0.5, 0 }, { 23.2, 13.8, 3, 4.4, 0.4, 1, 0 }, { 18.2, 13.6, 4.4, 4.2, 0, 1, 0 },
}
local function krzywa(P, u) -- Catmull-Rom przez punkty; u od 1 do #P
	local i = min(floor(u), #P - 1)
	local t = u - i
	local a, b, c, d = P[max(1, i - 1)], P[i], P[i + 1], P[min(#P, i + 2)]
	local w = {}
	for q = 1, 7 do w[q] = 0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t * t * t) end
	return V3(-w[1], w[2], -w[3]), w[4], V3(-w[5], w[6], -w[7]) -- budowla ma przód w −Z
end
local function cielsko(z, P, od, brzuch)
	local p0, zal, n = krzywa(P, 1), 0, od
	local KROK = 0.02
	for u = 1 + KROK, #P, KROK do
		local p, gr = krzywa(P, u)
		zal += (p - p0).Magnitude
		p0 = p
		if zal > 0.42 * gr + 0.35 then
			local dl = zal
			zal = 0
			n += 1
			local a, _, g = krzywa(P, max(1, u - 0.05))
			local kier = (p - a).Unit
			local bok = g:Cross(kier).Unit
			local cf = CFrame.fromMatrix(p, bok, kier:Cross(bok), kier)
			local l = dl * 1.5 + 0.2 * gr
			kos(z, "luska", cf, V3(gr, gr * 0.62, l), true)
			kos(z, "luska", cf, V3(gr * 0.66, gr * 0.98, l * 0.98), true)
			if brzuch then kos(z, "brzuch", cf * CF(0, -gr * 0.5, 0) * KAT(0, 0, pi), V3(gr * 0.72, gr * 0.14, dl * 1.05)) end
			if n % 2 == 0 and gr > 1.2 then kos(z, "grzeb", cf * CF(0, gr * 0.6, -0.1 * gr) * KAT(0.35, 0, 0), V3(0.16 * gr, 0.42 * gr, 0.34 * gr)) end
		end
	end
end
local function ogon(z) -- pędzel na końcu ogona
	local p = krzywa(TULOW, 1)
	for i, q in { { 0, 0.9, 0, 1.4, 2 }, { 0.9, 2.1, 0.3, 1.1, 2 }, { -0.8, 2.3, -0.2, 1, 2.2 }, { 0.1, 3.4, 0, 0.8, 1.8 } } do kos(z, "grzeb", CF(p + V3(q[1], q[2], q[3])) * KAT(0, 0, -0.3 * q[1]), V3(q[4], q[5], q[4])) end
end
local function glowa(z) -- pysk w −Z, środek czaszki w zerze, dł. ok. 14
	kostka(z, "luska", 0, 0.2, 0.2, 6, 5, 6, true)
	kostka(z, "luska", 0, -1, 0.4, 7, 2.9, 4, true)
	kostka(z, "luska", 0, 0.1, -5.2, 4.7, 2.4, 6, true)
	kostka(z, "luska", 0, 1.2, -7.4, 5, 1.5, 2.2)
	for _, s in { -1, 1 } do
		kostka(z, "ciemny", s * 1.4, 1.5, -8.35, 1, 0.7, 0.5)
		kostka(z, "biel", s * 2, -1.7, -7.5, 0.7, 1.2, 0.7) -- zęby
		kostka(z, "biel", s * 2.1, -1.5, -5.3, 0.6, 0.8, 0.6)
		kostka(z, "luska", s * 2.7, 1.3, -2.1, 1.5, 2.8, 2.8) -- oczodół z okiem z boku i z przodu
		z:obszar("oko", CF(s * 3.48, 0, -2.1) * KAT(0, -s * pi / 2, 0), 2.8, 2.6)
		kos(z, "luska2", CF(s * 2.7, 3, -2.2) * KAT(0.12, 0, -s * 0.12), V3(2, 0.8, 3.4)) -- brew
		kostka(z, "kwiat", s * 3.52, -1.1, -1.1, 0.2, 1.1, 1.6) -- rumieniec
		for i, q in { { 1.7, 3.4, 1.4, 1.5, 3 }, { 2.1, 5, 3.6, 1.2, 3 }, { 2.4, 6.9, 5.2, 0.85, 2.4 } } do kos(z, "zloto", CF(s * q[1], q[2], q[3]) * KAT(-0.65 - 0.1 * i, s * 0.12, 0), V3(q[4], q[4], q[5]), true) end
		kos(z, "zloto", CF(s * 2.9, 4.9, 2) * KAT(-0.9, s * 0.8, 0), V3(0.8, 0.8, 2.2)) -- odnoga rogu
		kos(z, "grzeb", CF(s * 4.1, 1.6, 1.4) * KAT(0, s * 0.6, s * 0.25), V3(0.7, 2.3, 3.6)) -- ucho
		for _, q in { { 3.1, 2.6, 3.4, 0.5 }, { 3.7, 0.2, 3.4, 0.25 }, { 3.5, -2, 3, -0.1 }, { 2.4, -3.4, 2.2, -0.3 } } do kos(z, "grzeb", CF(s * q[1], q[2], q[3]) * KAT(-q[4], s * 0.35, 0), V3(1.3, 1.5, 3)) end
		for i, q in { { 3, 0, -7.6, 1.0 }, { 5, -0.7, -6.2, 0.75 }, { 6.6, -1, -4.1, 0.45 } } do kos(z, "zloto", CF(s * q[1], q[2], q[3]) * KAT(0.3 - 0.15 * i, s * q[4], 0), V3(0.4, 0.4, 2.9), true) end -- wąsy
	end
	for _, q in { { 0, 3.5, 2.6, 1.6, 2 }, { 0, 3.4, 0.2, 1.1, 1.4 } } do kostka(z, "grzeb", q[1], q[2], q[3], q[4], q[5], 2) end
	kostka(z, "brzuch", 0, -1.1, -5.3, 4.9, 0.55, 6.1)
	kostka(z, "czerw", 0, -1.8, -4.2, 3.8, 1.2, 4.6)
	kos(z, "luska", CF(0, -3, -4) * KAT(0.2, 0, 0), V3(4, 1.2, 6.2), true)
	kos(z, "lampion", CF(0, -2.35, -4.6) * KAT(0.2, 0, 0), V3(2, 0.4, 4.4))
	for _, s in { -1, 1 } do kostka(z, "biel", s * 1.6, -2.7, -6.7, 0.6, 1, 0.6) end
	for _, q in { { 0, -4.6, -5.6, 1.7, 2 }, { 0, -5.9, -5.2, 1.1, 1.6 }, { -1.1, -4.3, -4.2, 1, 1.6 }, { 1.1, -4.3, -4.2, 1, 1.6 } } do kostka(z, "grzeb", q[1], q[2], q[3], q[4], q[5], q[4]) end -- bródka
end

---------------------------------------------------------------- skały: taras świątyni i klify w rogach
local function skalka(x, y, q) return if los(floor(x / 2), floor(y / 3), floor(q / 2)) > 0.62 then S.skala2 else S.skala end
local function wys_tarasu(x) -- w płytkach
	local a = abs(x)
	return if a < 13 then 12 elseif a < 18.5 then 9 + 3 * floor(1.2 * los(floor(x / 2), 3, 8)) else 6
end
local function tarasSwiatyni(z) -- 80 × 24, przód w −Z na −12
	z:bryla(function(x, y, q)
		local h, a = wys_tarasu(x), abs(x)
		if y > h then return nil end
		local gl = if a > 6 and a < 10 then 0 else floor(2.4 * los(floor(x / 2), floor(y / 6), 4)) -- przy wodospadzie równo
		if y < 3 and not (a > 6 and a < 10) then gl = max(0, gl - 1) end
		if q < -6 + gl then return nil end
		if y > h - 3 then return if los(floor(x / 3), 2, floor(q / 2)) > 0.3 then S.mech else S.gaszcz end
		if los(floor(x), 7, 1) > 0.6 and y > h - 6 and q < -4 + gl then return S.mech end -- mech spływa po ścianie
		return skalka(x, y, q)
	end, -20, 20, 0, 12, -6, 6, { gladki = true })
	for _, s in { -1, 1 } do
		kostka(z, "woda", s * 16, 4.7, -12.2, 5, 9.2, 1.4)
		kostka(z, "woda", s * 16, 9.3, -8.6, 5, 0.5, 8.4)
		for i, q in { { -2, 1.5 }, { 0.4, 2 }, { 2.4, 1.4 } } do kostka(z, "biel", s * 16 + q[1], 0.5, -13.2 - 0.3 * i, q[2] + 0.4, 1 + 0.25 * i, 1.8) end
		for _, e in { -3.4, 3.4 } do kostka(z, "skala", s * 16 + e, 9.6, -11.6, 1.8, 1.6, 2.2) end
	end
	kostka(z, "posag2", 0, 4.2, -12, 9, 6.4, 1.2) -- tablica z łapką za bramką
	z:obszar("lapa", CF(0, 1.8, -12.66), 6.4, 5.2)
end
local function wysKlifu(x, q)
	local r = max(abs(x) / 7, abs(q) / 5) + 0.16 * los(floor(x / 2), floor(q / 2), 6)
	return if r < 0.86 then 18 elseif r < 1.02 then 12 - 3 * floor(2 * los(floor(x / 2), floor(q / 2), 9)) else 0
end
local function klif(z) -- 28 × 20, wys. 13.5, na nim pagoda, z przodu wodospad
	z:bryla(function(x, y, q)
		local h = wysKlifu(x, q)
		if abs(x) < 1.5 and q < 0 then h = if q > -4 then 18 else 0 end -- wcięcie na wodospad
		if y > h then return nil end
		if y > h - 3 then return if los(floor(x / 2), 5, floor(q / 2)) > 0.35 then S.mech else S.gaszcz end
		if los(floor(x), 7, floor(q)) > 0.7 and y > h - 6 then return S.mech end
		return skalka(x, y, q)
	end, -7, 7, 0, 18, -5, 5, { gladki = true })
	kostka(z, "woda", 0, 6.9, -8.2, 3.2, 13.6, 1.2)
	kostka(z, "woda", 0, 13.8, -6, 3.2, 0.5, 4.8)
	for i, q in { { -1.4, 2 }, { 1.3, 2.4 }, { 0, 1.8 } } do kostka(z, "biel", q[1], 0.6, -9 - 0.4 * i, q[2], 1 + 0.3 * i, 2) end
	pagoda(z, 0, 13.5, 2, { { 12, 8, 5 }, { 8, 4, 5 } })
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z
local GORKI = { { { 4, -1.5, 5.5, 5 }, { -1.6, 4, 2.4, 1.2 } }, { { 5, 2, 5, 4 }, { 0, -4, 3, 2 } }, { { 4.4, 0, 5.5, 5 }, { -1, -4.6, 2.2, 1 } } } -- { x, z, promień, klocków w górę }
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if x > 7 then 2 elseif x > 4 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in GORKI[i] do h = max(h, floor(q[4] * min(1, 1.7 * (1 - max(abs(x - q[1]), abs(z - q[2])) / q[3])) + 0.5)) end
	return h
end
local function taras(z, i) -- 36 × 28: półki ze skały i mchu
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e >= n then nil elseif e == n - 1 then (if los(floor(x / 2), i, floor(w / 2)) > 0.32 then S.mech else S.gaszcz) else skalka(x, y, w)
	end, -9, 9, 0, 15, -7, 7, { gladki = true })
end

---------------------------------------------------------------- rośliny, lew, lampiony na sznurze
local KORONY = {
	{ { 0, 10.4, 0, 7, 3, 6.4 }, { -3.6, 9, 0.6, 4.6, 2.6, 4.8 }, { 3.8, 9.4, -0.4, 4.8, 2.8, 5 }, { 0.6, 8.6, -3.6, 5, 2.4, 3.4 }, { -0.4, 8.8, 3.6, 5, 2.4, 3.4 }, { 0.4, 12.6, 0.2, 4.6, 2, 4.4 }, { -5.8, 7.6, 0.2, 2.6, 2, 3 }, { 6.2, 7.8, 0.6, 2.4, 2.2, 2.8 }, { -2.4, 11.8, -1.4, 3, 1.8, 3 }, { 3, 11.4, 1.6, 3, 1.8, 3 }, { -3, 6.9, -2.6, 2.2, 1.8, 2.2 }, { 3.4, 7, -3, 2, 1.8, 2 } },
	{ { -1.6, 9.8, 0.4, 6.4, 2.8, 6 }, { 3.6, 8.2, -0.6, 5.4, 2.6, 5 }, { -5, 8.4, -0.4, 3.6, 2.4, 4.2 }, { 0, 8, -3.8, 4.4, 2.2, 3 }, { -1.4, 8.2, 3.8, 4.6, 2.2, 3 }, { -1, 11.8, 0, 4, 1.8, 3.8 }, { 6.4, 6.8, 0, 2.6, 2, 3 }, { 2.4, 10, 1.4, 3.2, 1.8, 3 }, { -6.6, 7, 1, 2, 1.8, 2.2 }, { 4.2, 6.2, -2.8, 2, 1.6, 2 } },
}
local function wisnia(z, i) -- wys. 13, szer. 14
	local s = if i == 1 then 1 else -1
	kos(z, "kora", CF(0.2 * s, 0.5, 0), V3(2.6, 1, 2.6))
	kos(z, "kora", CF(0.3 * s, 2.6, 0) * KAT(0, 0, 0.16 * s), V3(1.7, 4.4, 1.7))
	kos(z, "kora", CF(-0.5 * s, 6, 0) * KAT(0.1, 0, 0.3 * s), V3(1.3, 4, 1.3))
	kos(z, "kora", CF(1.9 * s, 5.9, -0.2) * KAT(0, 0, -0.85 * s), V3(0.95, 4.4, 0.95))
	kos(z, "kora", CF(-2.8 * s, 7, 0.3) * KAT(0, 0, 0.95 * s), V3(0.85, 3.6, 0.85))
	for j, q in KORONY[i] do kostka(z, if j == 1 or j % 3 == 0 then "kwiatj" else "kwiat", q[1], q[2], q[3], q[4], q[5], q[6], true) end
end
local function krzew(z) -- strzyżona azalia
	kostka(z, "gaszcz", 0, 0.9, 0, 3.4, 1.8, 3)
	kostka(z, "mech", 0.2, 2, 0.1, 2.3, 1, 2)
	for _, q in { { -1, 1.6, -1.55, 0.8 }, { 0.8, 1, -1.55, 0.9 }, { 0.3, 2.6, 0, 0.8 }, { -1.5, 1.2, 0.8, 0.8 }, { 1.6, 1.5, 0.3, 0.8 } } do kostka(z, "kwiat", q[1], q[2], q[3], q[4], q[4], q[4]) end
end
local function lew(z) -- kamienny lew-kot na cokole ze zwojem, wys. 10, przód w −Z
	kostka(z, "posag2", 0, 0.3, 0, 7, 0.6, 6.2)
	C.pudlo(z, { przod = "klucz", bok = "klucz", gora = "s_posag_4b" }, -3.2, 3.2, 0.6, 2.7, -2.8, 2.8)
	kostka(z, "posag", 0, 2.95, 0, 6.9, 0.5, 6.1)
	kostka(z, "posag2", 0, 4.6, 1.2, 4, 2.9, 2.8) -- tułów
	kostka(z, "posag", 0, 4.3, -0.4, 2.4, 2.2, 1.2)
	for _, s in { -1, 1 } do
		kostka(z, "posag", s * 2.1, 4.1, 1.2, 1.5, 1.8, 2.6) -- uda
		kostka(z, "posag", s * 1.3, 4.2, -1, 1.3, 2, 1.3) -- przednie łapy
		kostka(z, "posag", s * 1.4, 3.6, -1.9, 1.8, 0.9, 1.7)
		for i = -1, 1, 2 do kostka(z, "ciemny", s * 1.4 + 0.3 * i, 3.45, -2.77, 0.12, 0.5, 0.06) end -- palce
		kostka(z, "posag", s * 2, 9.95, -0.3, 1.5, 1.5, 1.1) -- uszy
		kostka(z, "kwiat", s * 2, 9.85, -0.88, 0.8, 0.8, 0.1)
		for _, q in { { 3.3, 9, 0.7, 1.5 }, { 3.7, 7.4, 0.4, 1.7 }, { 3.2, 5.8, 0, 1.6 }, { 1.7, 5.2, -0.8, 1.5 } } do -- loki grzywy: klocek z ciemniejszym oczkiem
			kostka(z, "posag", s * q[1], q[2], q[3], q[4], q[4], 1.9)
			kostka(z, "kamien2", s * q[1], q[2], q[3] - 0.98, 0.55, 0.55, 0.1)
		end
	end
	kostka(z, "posag2", 0, 7.7, 1.4, 6, 5, 2)
	kostka(z, "posag", 0, 7.4, -0.4, 5.6, 4, 3.2) -- głowa
	z:obraz("twarz", CF(0, 6.15, -2.03), { skala = 1 })
	kostka(z, "posag2", 0, 5.6, 3, 1.2, 3.2, 1) -- ogon
	kostka(z, "posag", 0, 7.4, 3.2, 1.8, 1.5, 1.5)
end
local SL, XL = 20, 47.4 -- odstęp słupów z lampionami i ich |x|
local function slup(z) -- czerwony słup, wys. 14
	kostka(z, "kamien2", 0, 0.5, 0, 2.6, 1, 2.6)
	for i = 0, 2 do kostka(z, "czerw", 0, 3 + 4 * i, 0, 1.1, 4, 1.1) end
	kostka(z, "zloto", 0, 13.2, 0, 1.7, 0.6, 1.7)
	kostka(z, "dach", 0, 13.8, 0, 2.4, 0.7, 2.4)
	kostka(z, "zloto", 0, 14.5, 0, 0.8, 0.8, 0.8)
end
local function zwis(u) return 12.4 - 2.6 * (1 - (2 * u - 1) ^ 2) end
local function girlanda(z) -- sznur między słupami wzdłuż Z, cztery lampiony
	for i = 0, 5 do
		local a, b = V3(0, zwis(i / 6), SL * (i / 6 - 0.5)), V3(0, zwis((i + 1) / 6), SL * ((i + 1) / 6 - 0.5))
		kos(z, "ciemny", CFrame.lookAt((a + b) / 2, b), V3(0.26, 0.26, (b - a).Magnitude + 0.1))
	end
	for i = 0, 3 do
		local u = (i + 0.5) / 4
		lampion(z, 0, zwis(u), SL * (u - 0.5), 0.9)
	end
end
local function zuraw(z) -- biały żuraw w locie, rozpiętość 9, dziób w −Z
	kostka(z, "biel", 0, 0, 0, 1.2, 1.1, 2.8, true)
	kos(z, "biel", CF(0, 0.5, -2) * KAT(0.3, 0, 0), V3(0.5, 0.5, 2.2), true)
	kostka(z, "biel", 0, 0.9, -3.3, 0.7, 0.7, 0.9)
	kostka(z, "czerw", 0, 1.3, -3.2, 0.5, 0.25, 0.6)
	kostka(z, "ciemny", 0, 0.8, -4.2, 0.25, 0.25, 1)
	kostka(z, "ciemny", 0, -0.1, 2.4, 1, 0.3, 2.2, true)
	for _, s in { -1, 1 } do
		kos(z, "biel", CF(s * 1.7, 0.6, 0) * KAT(0, 0, s * 0.4), V3(2.6, 0.3, 2), true)
		kos(z, "biel", CF(s * 3.5, 1.2, 0.2) * KAT(0, 0, s * 0.12), V3(1.6, 0.3, 1.6), true)
		kos(z, "ciemny", CF(s * 4.7, 1.3, 0.4) * KAT(0, 0, s * 0.05), V3(1, 0.26, 1.2), true)
	end
end
local function platki(z) -- chmura kwadratowych płatków, 16 × 22 × 16; cała spada i zaczyna od nowa nad kadrem
	for i = 1, 34 do
		local cf = CF(16 * (los(i, 1, 3) - 0.5), 22 * los(i, 2, 3), 16 * (los(i, 3, 3) - 0.5)) * KAT(6 * los(i, 4, 3), 6 * los(i, 5, 3), 0)
		local n = if i % 3 == 0 then "platek2" else "platek1"
		for _, q in { 0, pi } do z:obszar(n, cf * KAT(0, q, 0) * CF(0, -0.35, 0), 0.7, 0.7) end
	end
end

---------------------------------------------------------------- horyzont na kuli o promieniu 520: słońce, dwa pasma gór, obłoki
local function horyzont(z)
	local K, R = 0.0140, 520 -- bok kwadratu w radianach
	local N = floor(pi / K)
	local SL_A, SL_E, SL_R = 0.215, 0.080, 0.088 -- słońce: z lewej od pagody, w połowie za górami
	local OBL = {}
	for i = 1, 30 do
		local a = -pi + (i + 0.6 * los(i, 1, 9)) * 2 * pi / 30
		OBL[i] = { a, 0.10 + 0.24 * los(i, 3, 9) + 0.12 * min(1, abs(a)), 0.07 + 0.09 * los(i, 2, 9), 1 + floor(3 * los(i, 4, 9)) }
	end
	local g1, g2 = {}, {}
	for i = -N, N + 1 do
		local a = i * K
		g1[i] = 0.030 + 0.030 * abs(sin(a * 3.1 + 0.4)) + 0.022 * abs(sin(a * 7.3 + 1)) + 0.010 * abs(sin(a * 17))
		g2[i] = 0.012 + 0.022 * abs(sin(a * 4.3 + 2)) + 0.014 * abs(sin(a * 11 + 0.3))
	end
	local function co(i, j)
		local a, e = i * K, (j + 0.5) * K
		if e < g2[i] then return "gora2" elseif e < g1[i] then return "gora1" end
		for q, o in OBL do -- obłok: kilka rzędów o równym dole
			local rz = floor((e - o[2]) / K + 0.5)
			if rz >= 0 and rz <= o[4] then
				local w = o[3] * (1 - rz / (o[4] + 1.2))
				if abs(a - o[1] + 0.03 * rz * (q % 3 - 1)) < w then return if rz == o[4] then "obl1" elseif rz == 0 then "obl3" else "obl2" end
			end
		end
		local d = sqrt((a - SL_A) ^ 2 + (e - SL_E) ^ 2)
		return if d < SL_R * 0.8 then "slon1" elseif d < SL_R then "slon2" else nil
	end
	for j = -3, 32 do
		local od, bylo = nil, nil
		for i = -N, N + 1 do
			local n = if i > N then nil else co(i, j)
			if n ~= bylo or (od and i - od >= 6) then
				if bylo then
					local e, w = (j + 0.5) * K, (i - od) * K
					z:obszar(bylo, KAT(0, od * K + w / 2 - K / 2, 0) * KAT(e, 0, 0) * CF(0, 0, -R) * KAT(0, pi, 0) * CF(0, -K * R / 2, 0), w * R * cos(e) + 0.1, K * R + 0.1)
				end
				od, bylo = i, n
			end
		end
	end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local function o(dol, wys, rozrzut) return { cien = { dol, 1, wys }, rozrzut = rozrzut or 0.03 } end
	b("tarasSwiatyni", tarasSwiatyni, o(0.86, 8, 0.05))
	b("pagoda", function(z) -- najwyższa pagoda i dwa domy po bokach; dół na zerze
		pagoda(z, 0, 0, 0, { { 20, 16, 5 }, { 16, 12, 5 }, { 12, 8, 5 }, { 8, 8, 6 } }, true, "tyl")
		pagoda(z, 29.5, -2.3, -2, { { 8, 8, 4.6 }, { 4, 4, 5 } }, nil, "tyl")
		pagoda(z, -34, -2.3, -3, { { 8, 8, 4.6 } }, nil, "tyl")
	end, o(0.9, 10))
	b("smok", function(z)
		cielsko(z, TULOW, 0, false)
		cielsko(z, SZYJA, 0, true)
		ogon(z)
	end, o(0.94, 10))
	b("glowa", glowa, { cien = { 1, 1, 1 } })
	b("klif", klif, o(0.84, 12, 0.05))
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, o(0.86, 7, 0.05)) end
	for i = 1, 2 do b("wisnia" .. i, function(z) wisnia(z, i) end, o(0.82, 9)) end
	b("krzew", krzew, o(0.8, 2))
	b("lew", lew, o(0.86, 5))
	b("slup", slup, o(0.82, 5))
	b("girlanda", girlanda, { cien = { 1, 1, 1 } })
	b("lampion", function(z) lampion(z, 0, 2, 0, 1) end, { cien = { 1, 1, 1 } })
	b("domek", function(z) pagoda(z, 0, 0, 0, { { 8, 8, 5 }, { 4, 4, 5 } }) end, o(0.86, 6))
	b("zuraw", zuraw, { cien = { 1, 1, 1 }, zGory = true })
	b("platki", platki, { cien = { 1, 1, 1 }, zGory = true })
	b("horyzont", horyzont, { cien = { 1, 1, 1 }, zGory = true })
end
local WWI, WDO = { 1.2, 5, 5, 13 }, { 5, 8, 4, 15 } -- zasłony: wiśnia, domek
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function rusza(n, f, sk)
		local w = k.daj(n, f(0), sk)
		c.rusza(w, f)
		return w
	end
	local function wis(x, z, sk, i, y) daj("wisnia" .. i % 2 + 1, x, z, { sk = sk, y = y, kat = 1.7 * i, cien = if y then nil else 5, wys = WWI }) end

	-- koniec świata: taras ze świątynią zamyka pas zamiast ściany
	local ZT, ZP, H = -68, -71.5, 9
	Swiat.zaslona(k.daj("tarasSwiatyni", CF(0, 0, ZT) * KAT(0, PRZOD, 0)).cz, { { V3(-40, 0, ZT - 12 + zl), V3(40, 9, ZT + 12 + zl) } })
	Swiat.zaslona(k.daj("pagoda", CF(0, H, ZP) * KAT(0, PRZOD, 0)).cz, { { V3(-12, H, ZP - 10 + zl), V3(12, H + 10, ZP + 10 + zl) }, { V3(-8, H + 10, ZP - 7 + zl), V3(8, H + 21, ZP + 7 + zl) } })
	Swiat.zaslona(k.daj("smok", CF(0, H, ZP) * KAT(0, PRZOD, 0)).cz, { { V3(-23, H, ZP - 12 + zl), V3(29, H + 18, ZP + 15 + zl) } })
	local GL = CFrame.lookAlong(V3(17, H + 13.5, ZP + 5.8), V3(-0.86, -0.1, 0.5))
	local gl = rusza("glowa", function(t) return GL * CF(0, 0.35 * sin(t * 0.9), 0) * KAT(0.05 * sin(t * 0.9 + 0.8), 0.07 * sin(t * 0.5), 0.03 * sin(t * 0.7)) end, 1.2)
	Swiat.zaslona(gl.cz, { { V3(5, H + 9, ZP + zl), V3(22, H + 23, ZP + 14 + zl) } })
	c.cien(0, ZT, 40, 12, 5, 0.42)
	local X, KON = c.LD.HX, c.LD.KONIEC
	c.C.sciana(c, V3(-X, 0, KON), V3(-39, 0, KON), pi)
	c.C.sciana(c, V3(39, 0, KON), V3(X, 0, KON), pi)
	c.C.boki(c, KON, c.LD.DO)
	for _, x in { -1, 1 } do
		k.daj("wieza", CF(x * (X + 1), 0, KON - 1))
		daj("klif", x * 57, -64, { kat = PRZOD - x * 0.42, cien = 12, wys = { 13, 14, 8, 28 } })
		for i, q in { { 30.5, -52, 0.8 }, { 38, -55, 1 }, { 45, -44, 0.95 }, { 66, -46, 1.05 } } do wis(x * q[1], q[2], q[3], i + (if x > 0 then 1 else 0)) end
		for _, q in { { 25, -53.5 }, { 44, -54 }, { 57, -46.5 }, { 34.5, -48 } } do daj("krzew", x * q[1], q[2], { kat = q[1], cien = 2, male = true }) end
	end

	for _, q in { { -8.5, 9, -57.5 }, { 10.5, 9, -58 }, { -24, 9, -60 }, { 25, 9, -59 } } do daj("krzew", q[1], q[3], { y = q[2], kat = q[1], sk = 0.9 }) end
	wis(-37.5, -63, 0.7, 1, 6.7)
	wis(25.5, -57.5, 0.55, 2, 6.7)

	-- skalne półki za trybunami, a na nich wiśnie i domki
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ)) end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 4, -1.5, "domek", 0.85 }, { 1, 1, 4.6, "wis", 0.95 }, { 1, 5.5, 4.6, "wis", 0.8 }, { 2, 5, 2, "wis", 1.05 }, { 2, -0.6, -3.6, "wis", 0.8 }, { 3, 4.6, 0, "wis", 1.1 }, { 3, 1, 5, "wis", 0.9 },
		{ 4, 5, 2, "wis", 1.05 }, { 4, -0.4, -3.6, "wis", 0.85 }, { 5, 4, -1.5, "wis", 1.15 }, { 5, 1, 4.6, "wis", 0.95 }, { 6, 4.4, 0, "domek", 0.85 }, { 6, 1, 5, "wis", 0.85 },
	} do
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		if q[4] == "wis" then wis(x, z, q[5], i, y) else daj("domek", x, z, { sk = q[5], y = y, kat = x / abs(x) * pi / 2, wys = WDO }) end
	end

	-- lampiony nad trybunami: słupy co 20 studów, sznury lekko się kołyszą
	for _, x in { -1, 1 } do
		for i = 0, 4 do daj("slup", x * XL, -21 + SL * i, { cien = 1.6, wys = { 0.8, 15, 0.8, 15 } }) end
		for i = 0, 3 do
			local p = CF(x * XL, 12.8, -11 + SL * i)
			Swiat.drobne(rusza("girlanda", function(t) return p * KAT(0, 0, 0.09 * sin(t * 1.1 + i * 1.3 + x)) * CF(0, -12.8, 0) end).cz, p.Z + zl)
		end
	end

	-- przy wejściu i wzdłuż płotu
	for _, x in { -1, 1 } do
		daj("lew", x * 36.6, 84.4, { kat = pi, sk = 1.12, cien = 4, wys = { 3.4, 11.5, 0, 0 } })
		daj("wieza", x * 41, 69 + 0 * DZ, { sk = 0.62, cien = 2.6, wys = { 1.6, 9, 4, 19 } })
		wis(x * 50, 77, 1.15, if x > 0 then 1 else 2)
		wis(x * 64, 68, 1.2, if x > 0 then 2 else 1)
		for _, q in { { 40.5, 76 }, { 44, 64.5 }, { 58, 78 } } do daj("krzew", x * q[1], q[2], { kat = q[1], cien = 2, male = true }) end
	end

	-- wzgórza, na najbliższych pagody
	local G1, G2 = { "gaszcz", "mech" }, { "dal", "dals" }
	c.C.pagorki(c, { { -112, 40, 44, 14, G1 }, { 114, -34, 46, 15, G1 }, { -120, -64, 54, 20, G2 }, { 122, 50, 56, 18, G2 }, { -66, -136, 50, 15, G2 }, { 72, -138, 54, 17, G2 } })
	for _, q in { { -112, 13, 40, 1.2 }, { 114, 14, -34, 1.2 }, { -66, 14, -136, 1.5 }, { 72, 16, -138, 1.5 } } do k.daj("domek", CF(q[1], q[2], q[3]) * KAT(0, if q[3] < -100 then PRZOD else pi / 2, 0), q[4]) end

	-- w powietrzu: płatki, żurawie, lampiony
	for i, q in { { -44, 30 }, { 45, 8 }, { 44, 52 }, { -45, -8 }, { -30, -46 }, { 31, -47 }, { -52, 72 }, { 53, 74 } } do
		local v, od = 1.9 + 0.3 * los(i, 1, 1), 56 * los(i, 2, 1)
		local w = rusza("platki", function(t)
			return CF(q[1] + 1.4 * sin(t * 0.6 + i), 32 - (t * v + od) % 56, q[2] + 1.4 * cos(t * 0.5 + i)) * KAT(0, 0.3 * sin(t * 0.2 + i), 0)
		end)
		Swiat.drobne(w.cz, q[2] + zl, 120)
	end
	for i = 1, 3 do
		rusza("zuraw", function(t)
			local a = 0.17 * t + 0.55 * i
			return CF(46 * cos(a) - 6, 31 + 2.2 * i + 1.2 * sin(t * 0.9 + i), -108 + 20 * sin(a)) * KAT(0, pi - a, 0) * KAT(0, 0, 0.22 + 0.12 * sin(t * 2.4 + i))
		end, 1.1)
	end
	for i, q in { { -44, 30, -96 }, { 48, 33, -100 }, { -76, 26, -84 }, { 82, 27, -88 }, { -30, 40, -120 }, { 40, 42, -126 } } do
		rusza("lampion", function(t) return CF(q[1] + 1.6 * sin(t * 0.21 + i), q[2] + 1.8 * sin(t * 0.33 + 2 * i), q[3]) end, 1.5)
	end
	Swiat.drobne(k.daj("horyzont", CF()).cz, zl - 95) -- nie świeci nad HAUNTED HOLLOW
end
return st
