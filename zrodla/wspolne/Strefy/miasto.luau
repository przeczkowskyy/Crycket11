--!optimize 2
-- PAS 8, NEON CITY Z KLOCKÓW: miasto nocą po deszczu. Z daleka poznaje się je po wielkim hologramie kota, który unosi się nad projektorem w lewym dalekim rogu.
-- Wejście to dwie ciemne bramy z różowym neonem, przy nich automaty z napojami. Z prawej za trybuną po wiadukcie jeździ biały pociąg, dalej wieżowiec z piłką, z lewej domy ze sklepami i szyldem z łapką.
-- Od kosmosu różni je wszystko naraz: granatowe niebo z różową łuną, turkusowa murawa z cyjanowymi liniami, ciemna mokra ulica i zapalone okna aż po horyzont.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local E = require(Wspolne:WaitForChild("Siatki")).E -- barwa z ekranu → barwa Neonu
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasMiasto")),
	"rbxassetid://82262069571033",
	"rbxassetid://89261430410533",
	"rbxassetid://129860201948244")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local ROZ, CYJAN, ZOLTY, BIALY = E(RGB(255, 84, 206)), E(RGB(70, 232, 255)), E(RGB(255, 208, 84)), E(RGB(236, 250, 255))
local NEON = { neon = { RGB(255, 255, 255), Enum.Material.Neon } } -- barwę Neonu niosą wierzchołki, więc jedna siatka ma kilka barw

---------------------------------------------------------------- bryły: te same trzy co w kosmosie, najtańsze, jakie się da
local function kos(z, skora, cf, r, przod) -- klocek obrócony dowolnie, bez spodu, całe pola skóry rozciągnięte na ścianki: 10 trójkątów; przod: inny obrazek z przodu (−Z)
	local n = "s_" .. skora .. (if max(r.X, r.Z) > 3 then "_4" else "_2") .. (if r.Y < 1.1 then "p" else "b")
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	z:obszar(przod or n, cf * CF(0, -y, -w), r.X, r.Y):obszar(n, cf * CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y)
	for _, s in { -1, 1 } do z:obszar(n, cf * CF(s * x, -y, 0) * KAT(0, -s * pi / 2, 0), r.Z, r.Y) end
	z:obszar(n, cf * CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z)
end
local function kostka(z, skora, p, r, przod) kos(z, skora, CF(p), r, przod) end
local function swiatlo(z, kol, cf, r) -- świecący klocek w warstwie neonu, 12 trójkątów
	z.w = "neon"
	local x, y, w = r.X / 2, r.Y / 2, r.Z / 2
	for _, q in { { CF(0, -y, -w), r.X, r.Y }, { CF(0, -y, w) * KAT(0, pi, 0), r.X, r.Y }, { CF(x, -y, 0) * KAT(0, -pi / 2, 0), r.Z, r.Y }, { CF(-x, -y, 0) * KAT(0, pi / 2, 0), r.Z, r.Y }, { CF(0, y, -w) * KAT(pi / 2, 0, 0), r.X, r.Z }, { CF(0, -y, w) * KAT(-pi / 2, 0, 0), r.X, r.Z } } do z:obszar("mp", cf * q[1], q[2], q[3], kol) end
	z.w = ""
end
local function rurka(z, kol, x, y, w, sx, sy, sz) swiatlo(z, kol, CF(x, y, w), V3(sx, sy, sz)) end
local function pas(z, skora, x0, x1, y, h, z0, z1) z:pret(S[skora], V3((x0 + x1) / 2, y + h / 2, (z0 + z1) / 2), V3(x1 - x0, h, z1 - z0)) end -- gzyms i cokół: skóra nie rozciąga się na długich ściankach
local OKNA = { z = { "fz1", "fz2", "fz3" }, c = { "fc1", "fc2", "fc3" }, r = { "fr1", "fr2", "fr3" } }
local function bryla(z, o, sx, sz, y0, y1) z:szesc({ bok = OKNA[o], gora = "dach" }, -sx / 2, sx / 2, y0, y1, -sz / 2, sz / 2, { u = sx / 2 % 4 }) end -- piętra z oknami: wymiary w czwórkach
local function znak(z, obraz, cf, w, h, kol, gr) -- szyld z obrazkiem: przód w −Z, środek w cf, dookoła świecąca rurka ze ściętymi rogami
	gr = gr or 1
	kos(z, "granat", cf, V3(w + 1.4, h + 1.4, gr))
	z:obszar(obraz, cf * CF(0, -h / 2, -gr / 2 - 0.05), w, h)
	local g = max(0.3, 0.035 * w)
	for _, s in { -1, 1 } do
		swiatlo(z, kol, cf * CF(0, s * (h / 2 + 0.35), -gr / 2 - 0.1), V3(w - 0.4, g, 0.4))
		swiatlo(z, kol, cf * CF(s * (w / 2 + 0.35), 0, -gr / 2 - 0.1), V3(g, h - 0.4, 0.4))
	end
end

local st = {
	Mi = Mi, ziemia = RGB(94, 98, 154), cien = RGB(14, 20, 62), linie = RGB(222, 255, 255), biel = S.biel, flaga = S.roz,
	odmiany = { ulica = { "ulica1", "ulica2", "ulica1", "ulica2", "ulica1", "ulica3", "ulica4", "ulica2", "ulica5" }, jezdnia = { "jezdnia" }, zebra = { "zebra" }, krata = { "krata" } },
	trybuna = { S.listwa_r, S.siedz },
	sciezka = { S.cyjan, S.roz }, szyld = { y = 13.2, z = -3, rama = S.roz, rama2 = S.roz },
}
local PZ = C.taras(8) -- środek pasa wzdłuż Z
local TX, TZ0, TZ1 = 65, -37, 83 -- wiadukt z prawej: oś i końce
function st.pole(x, z)
	if abs(x) < 11 and z < -36 then return "krata" end -- za bramką podłoga hologramu
	if z > 77.9 and z < 82.1 and abs(x) < 15.9 then return "zebra" end
	if abs(x) > 60 and abs(x) < 70 then return "jezdnia" end
	return "ulica"
end
function st.slupek(z, q, i) -- ciemny słupek z lampką
	kostka(z, "beton", V3(0, 0.95, q), V3(1, 1.9, 1))
	kostka(z, if i % 2 == 0 then "roz" else "zolty", V3(0, 2.15, q), V3(1.15, 0.5, 1.15))
end
function st.przeslo(z, q, dl)
	kostka(z, "bursztyn", V3(0, 1.5, q), V3(0.5, 0.6, dl - 1))
	kostka(z, "roz", V3(0, 0.7, q), V3(0.35, 0.3, dl - 1))
end

---------------------------------------------------------------- mur: parter domów z oknami i neonową listwą
function st.mur(z, i)
	z:bryla(function(x, y)
		local e = floor(x + 4)
		if y < 3 then return S.granat end
		if e == 0 or (i == 2 and e == 5) then return S.beton end
		if y > 12 then return if i == 1 and e > 2 and e < 7 then S.beton2 else nil end
		if y > 9 then return if i == 1 then S.listwa_r else S.listwa_c end
		if y > 6 then return S.beton2 end
		return if i == 1 then (if e < 5 then S.okna_z else S.beton2) elseif e < 5 then S.beton2 else S.okna_c
	end, -4, 5, 0, 14, 0, 1, { wzdluz = "x", gladki = true })
end
function st.wieza(z) -- narożna wieżyczka: dwa pasy okien i różowa korona
	pas(z, "granat", -3, 3, 0, 2, -3, 3)
	for i = 0, 7 do kostka(z, if i == 2 then "okna_c" elseif i == 5 then "okna_z" else "beton2", V3(0, 3.125 + 2.25 * i, 0), V3(4.4, 2.25, 4.4)) end
	kostka(z, "beton", V3(0, 20.5, 0), V3(5.6, 1, 5.6))
	kostka(z, "okna_r", V3(0, 22.1, 0), V3(4, 2.2, 4))
	kostka(z, "roz", V3(0, 23.6, 0), V3(4.8, 0.8, 4.8))
end

---------------------------------------------------------------- wejście: dwie ciemne nogi z podświetloną łapką, pas cyjanowych okien, na barkach różowe latarnie
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		pas(z, "beton", x - 2.7, x + 2.7, 0, 1.3, -2.7, 2.7)
		pas(z, "beton2", x - 2.35, x + 2.35, 1.3, 0.8, -2.35, 2.35)
		for i = 0, 2 do pas(z, "beton2", x - 2, x + 2, 2.1 + 1.75 * i, 1.75, -2, 2) end
		for _, w in { -1, 1 } do
			z:obszar("znak_lapa", CF(x, 2.6, w * 2.12) * KAT(0, if w < 0 then 0 else pi, 0), 3, 4)
			z:obszar("swiatla", CF(x + w * 2.06, 2.7, 0) * KAT(0, -w * pi / 2, 0), 1.5, 3.9)
		end
		kostka(z, "beton", V3(x, 7.7, 0), V3(5, 0.8, 5))
		kostka(z, "okna_c", V3(x, 8.8, 0), V3(4.4, 1.5, 4.4))
		-- latarnia na barku
		kostka(z, "beton2", V3(s * 7.4, 15.6, 0), V3(4.6, 1.1, 4.4))
		kostka(z, "okna_z", V3(s * 7.4, 17, 0), V3(3.8, 1.8, 3.6))
		kostka(z, "beton", V3(s * 7.4, 18.25, 0), V3(5, 0.7, 4.8))
		kostka(z, "roz", V3(s * 7.4, 19, 0), V3(3.6, 0.8, 3.4))
		kostka(z, "roz", V3(s * 7.4, 19.7, 0), V3(1.8, 0.6, 1.8))
	end
	pas(z, "beton", -9.9, 9.9, 9.55, 1.9, -2.6, 2.6)
	pas(z, "beton2", -9.4, 9.4, 11.45, 1.9, -2.2, 2.2)
	pas(z, "beton", -9.9, 9.9, 13.35, 1.75, -2.6, 2.6)
	z:klocek(S.beton2, -2, 20.2, -1, 4, 2, 2)
end
local function neon_bramy(z) -- światła bramy: osobny wzór, bo Czesci robi łuk bez warstwy neonu
	for _, s in { -1, 1 } do
		local x = s * 6.7
		for _, w in { -1, 1 } do -- ramka łapki
			for _, e in { -1, 1 } do
				rurka(z, ROZ, x + e * 1.65, 4.6, w * 2.2, 0.3, 4.4, 0.3)
				rurka(z, ROZ, x, 4.6 + e * 2.15, w * 2.2, 3, 0.3, 0.3)
			end
		end
		for i = 0, 2 do rurka(z, if i == 1 then CYJAN else ROZ, s * (10.5 - 0.3 * abs(i - 1)), 11.6 + 1.2 * i, 0, 1.6 - 0.6 * abs(i - 1), 0.4, 0.5) end -- pręty po bokach szyldu
	end
end

---------------------------------------------------------------- hologram kota: głowa z klocków w świecącej kratce, przód w −Z, dół w zerze, 28 × 25 × 10 studów
local SZER = { 4, 6, 7, 7, 7, 7, 7, 6 } -- połowa szerokości w polach, klocek po klocku
local function glowa(x, e) -- ile pól w głąb ma to miejsce (połowa), 0: nic
	local a = abs(x)
	if e < 8 then
		local d = SZER[e + 1] - a
		return if d < 0 then 0 elseif d < 1 or e == 0 or e == 7 then 1.6 else 2.6
	end
	return if a < ({ 2, 3, 5 })[e - 7] then 0 else 1.6 -- uszy
end
local function holokot(z)
	z:bryla(function(x, y, q)
		if abs(q) > glowa(x, floor(y / 3)) then return nil end
		local b = x + 0.5 * floor(y / 9) -- barwa przechodzi w bok jak na szyldzie: cyjan, fiolet, róż
		return if b > 2 then S.holo elseif b > -2.5 then S.holo2 else S.holo3
	end, -7, 7, 0, 33, -3, 3, { gladki = true })
	local function kreska(kol, x, y, w, h, wz) rurka(z, kol, x, y, wz or -6.1, w, h, 0.5) end
	for _, s in { -1, 1 } do
		for i, q in { { -2, 0 }, { -1, 1 }, { 0, 1.5 }, { 1, 1 }, { 2, 0 } } do kreska(BIALY, s * 6.2 + q[1] * 1.15, 10.4 + q[2], 1.2, 1.2) end -- uśmiechnięte oczy
		kreska(ROZ, s * 9.4, 7.2, 2.6, 1)
		kreska(BIALY, s * 0.95, 4.9, 1, 1) -- pyszczek „w”
		kreska(BIALY, s * 1.95, 4.1, 1.2, 1)
		kreska(BIALY, s * 3, 4.9, 1, 1)
		for i = -1, 1 do swiatlo(z, CYJAN, CF(s * 15, 7.4 + 1.9 * i, -3) * KAT(0, 0, s * i * 0.16), V3(3.8, 0.45, 0.45)) end -- wąsy
		-- obrys: schodki sylwetki
		local kol = if s > 0 then CYJAN else ROZ
		for e = 0, 7 do rurka(z, kol, s * (2 * SZER[e + 1] + 0.1), 2.25 * e + 1.125, -3.6, 0.45, 2.25, 0.45) end
		for _, q in { { 8, 7, 2 }, { 9, 7, 3 }, { 10, 7, 5 } } do
			rurka(z, kol, s * (2 * q[2] + 0.1), 2.25 * q[1] + 1.125, -3.6, 0.45, 2.25, 0.45)
			do rurka(z, kol, s * (2 * q[3] - 0.1), 2.25 * q[1] + 1.125, -3.6, 0.45, 2.25, 0.45) end
		end
		rurka(z, ROZ, s * 10, 19.6, -3.5, 4, 1.6, 0.8) -- różowe wnętrze ucha
		rurka(z, ROZ, s * 11, 21.2, -3.5, 2.2, 1.6, 0.8)
	end
	kreska(ROZ, 0, 6.6, 2.2, 0.9)
	kreska(BIALY, 0, 5.7, 0.9, 0.9)
end
local function projektor(z) -- okrągły podest pod hologramem: ciemny bęben, na przemian różowe i cyjanowe słupy światła, wys. 7,5
	local function krag(skora, y, w, h)
		z:pret(S[skora], V3(0, y, 0), V3(w, h, w * 0.6)):pret(S[skora], V3(0, y - 0.03, 0), V3(w * 0.6, h - 0.06, w)):pret(S[skora], V3(0, y - 0.05, 0), V3(w * 0.84, h - 0.1, w * 0.84))
	end
	krag("granat", 0.6, 25, 1.2)
	krag("beton2", 3.3, 20, 4.2)
	krag("beton", 5.9, 23, 1)
	krag("listwa_c", 6.8, 16, 0.8)
	for i = 0, 15 do
		local cf = KAT(0, (i + 0.5) * pi / 8, 0)
		local r = ({ 9.9, 9.8 })[i % 2 + 1]
		swiatlo(z, if i % 2 == 0 then ROZ else CYJAN, cf * CF(0, 3.3, -r), V3(1.3, 3.8, 0.6))
	end
	for i = 0, 3 do swiatlo(z, CYJAN, KAT(0, i * pi / 2, 0) * CF(0, 7.3, -5), V3(6, 0.4, 0.8)) end
end
local function obrecz(z) -- pierścień skanera: osiem rurek, promień 9
	for i = 0, 7 do swiatlo(z, if i % 2 == 0 then CYJAN else ROZ, KAT(0, i * pi / 4, 0) * CF(0, 0, -9), V3(5.4, 0.35, 0.35)) end
end

---------------------------------------------------------------- domy przy boisku: przód w −Z
local function wiezaLapa(z) -- 16 × 16, wys. 36, wielka łapka
	pas(z, "granat", -8.5, 8.5, 0, 1.5, -8.5, 8.5)
	bryla(z, "z", 16, 16, 0, 28)
	pas(z, "listwa_r", -8.6, 8.6, 27.6, 1.2, -8.6, 8.6)
	bryla(z, "r", 12, 12, 28, 32)
	pas(z, "beton", -6.6, 6.6, 32, 1, -6.6, 6.6)
	kostka(z, "okna_r", V3(0, 34.1, 0), V3(7, 2.2, 7))
	kostka(z, "beton", V3(0, 35.6, 0), V3(8, 0.8, 8))
	kostka(z, "stal", V3(0, 38.4, 0), V3(0.5, 5, 0.5))
	rurka(z, ROZ, 0, 41.2, 0, 0.9, 0.9, 0.9)
	znak(z, "znak_lapa", CF(0, 18.6, -8.7), 13, 11.6, ROZ, 1.2)
	pas(z, "beton", -4, 4, 6, 1, -11, -8) -- daszek nad wejściem
	z:obszar("witryna", CF(0, 1.4, -8.6), 11, 4.6)
end
local function wiezaPilka(z) -- 16 × 16, wys. 40, piłka na granacie; na dachu różowe okna jak na wzorze
	pas(z, "granat", -8.5, 8.5, 0, 1.5, -8.5, 8.5)
	bryla(z, "c", 16, 16, 0, 32)
	pas(z, "beton", -8.8, 8.8, 31.8, 1.2, -8.8, 8.8)
	for i = 0, 1 do pas(z, "okna_r", -6, 6, 33 + 2.25 * i, 2.25, -6, 6) end
	pas(z, "beton", -6.8, 6.8, 37.5, 1, -6.8, 6.8)
	kostka(z, "roz", V3(-3, 39.4, 0), V3(4, 1.8, 5))
	kostka(z, "stal", V3(4, 41.4, 0), V3(0.5, 6, 0.5))
	rurka(z, CYJAN, 4, 44.6, 0, 0.9, 0.9, 0.9)
	znak(z, "znak_pilka", CF(0, 19.4, -8.7), 13, 13, ROZ, 1.2)
	for _, s in { -1, 1 } do rurka(z, CYJAN, s * 8.1, 16, -8.1, 0.5, 27, 0.5) end
end
local function dom(z, o, h, pion, kol) -- kamienica 12 × 12: sklep na parterze, markiza, pionowy szyld przy rogu, zbiornik na dachu
	bryla(z, o, 12, 12, 0, h)
	pas(z, "granat", -6.3, 6.3, 0, 1, -6.3, 6.3)
	z:obszar("witryna", CF(0, 0.9, -6.36), 10.5, 5.1)
	kos(z, "markiza", CF(0, 6.9, -7.4) * KAT(-0.35, 0, 0), V3(11.6, 0.5, 3))
	pas(z, "beton", -6.5, 6.5, h, 1, -6.5, 6.5)
	kos(z, "granat", CF(-7, h - 6.5, -4.6), V3(1.6, 11, 3.6)) -- szyld wystaje w bok, obrazki z obu stron
	for _, s in { -1, 1 } do z:obszar(pion, CF(-7, h - 11.6, -4.6 + s * 1.86) * KAT(0, if s < 0 then 0 else pi, 0), 1.5, 10.2) end
	z:obszar(pion, CF(-7.86, h - 11.4, -4.6) * KAT(0, pi / 2, 0), 3.2, 9.8)
	for _, s in { -1, 1 } do rurka(z, kol, -7, h - 6.5 + s * 5.7, -4.6, 1.8, 0.4, 3.8) end
	kostka(z, "beton2", V3(2.4, h + 2.2, 1.6), V3(5, 2.4, 5))
	kostka(z, "stal", V3(-3, h + 2.4, 2.6), V3(3, 2.8, 3))
	kostka(z, "czerw", V3(-3, h + 4.1, 2.6), V3(3.4, 0.6, 3.4))
end
local function budka(z, obraz, kol, skora) -- niski sklep z wielkim szyldem na dachu: 13 × 8, z szyldem wys. 11.5
	pas(z, "granat", -6.5, 6.5, 0, 0.9, -4, 4)
	for i = 0, 2 do pas(z, if i == 2 then skora else "beton2", -6, 6, 0.9 + 1.75 * i, 1.75, -3.6, 3.6) end
	z:obszar("witryna", CF(0, 0.9, -3.68), 10.6, 4.3)
	kos(z, "markiza", CF(0, 6.1, -4.7) * KAT(-0.35, 0, 0), V3(12.4, 0.5, 2.8))
	pas(z, "beton", -6.5, 6.5, 6.15, 0.7, -4, 4)
	znak(z, obraz, CF(0, 9.4, -1.6), 7, 4.4, kol, 1)
	for _, s in { -1, 1 } do kostka(z, "czerw", V3(s * 5.6, 4.7, -5.4), V3(1.2, 1.5, 1.2)) end -- lampiony
end

---------------------------------------------------------------- wieżowce za murem: zaczynają się we mgle, liczy się sylwetka
local function wiezowiec(z, i)
	if i == 1 then -- schodkowy, żółte okna
		bryla(z, "z", 16, 16, 0, 28) bryla(z, "z", 12, 12, 28, 40) bryla(z, "r", 8, 8, 40, 48)
		pas(z, "listwa_r", -8.4, 8.4, 27.6, 1, -8.4, 8.4)
		pas(z, "listwa_r", -6.4, 6.4, 39.6, 1, -6.4, 6.4)
		kostka(z, "beton", V3(0, 48.5, 0), V3(9, 1, 9))
		kostka(z, "stal", V3(0, 53, 0), V3(0.8, 8, 0.8))
		rurka(z, ROZ, 0, 57.6, 0, 1.2, 1.2, 1.2)
	elseif i == 2 then -- cyjanowa płyta z rurą przez całą wysokość
		bryla(z, "c", 20, 12, 0, 44)
		pas(z, "beton", -10.6, 10.6, 44, 1.4, -6.6, 6.6)
		pas(z, "okna_c", -6, 6, 45.4, 2.25, -4, 4)
		kostka(z, "cyjan", V3(0, 48.1, 0), V3(13, 0.9, 9))
		for _, s in { -1, 1 } do rurka(z, CYJAN, s * 10.1, 28, -6.1, 0.8, 31, 0.8) end
	elseif i == 3 then -- różowy z koroną
		bryla(z, "r", 12, 12, 0, 36)
		pas(z, "beton", -7, 7, 36, 1.2, -7, 7)
		for e = 0, 1 do pas(z, "okna_r", -5, 5, 37.2 + 2.25 * e, 2.25, -5, 5) end
		kostka(z, "roz", V3(0, 42.3, 0), V3(11.4, 1.2, 11.4))
		for _, s in { -1, 1 } do kostka(z, "stal", V3(s * 3, 45.4, 0), V3(0.7, 5, 0.7)) rurka(z, ROZ, s * 3, 48.2, 0, 1, 1, 1) end
	else -- dwa zrośnięte, niebieski i żółty
		z:szesc({ bok = OKNA.c, gora = "dach" }, -12, 0, 0, 52, -6, 6) z:szesc({ bok = OKNA.z, gora = "dach" }, 0, 12, 0, 36, -6, 6)
		pas(z, "listwa_c", -12.4, 0.2, 51.6, 1, -6.4, 6.4)
		pas(z, "listwa_r", 0.2, 12.4, 35.6, 1, -6.4, 6.4)
		kostka(z, "beton", V3(-6, 54, 0), V3(6, 3, 6))
		rurka(z, CYJAN, -6, 56, 0, 6.6, 0.8, 6.6)
		kostka(z, "zolty", V3(6, 37.6, 0), V3(5, 2, 5))
	end
end

---------------------------------------------------------------- wiadukt i pociąg
local function tor(z, dl) -- przęsło wzdłuż Z o długości dl, wierzch na 15.65, filar w środku
	pas(z, "granat", -2.6, 2.6, 0, 1.2, -2.6, 2.6)
	for i = 0, 4 do pas(z, "beton", -1.6, 1.6, 1.2 + 2.25 * i, 2.25, -1.6, 1.6) end
	pas(z, "beton", -3.6, 3.6, 12.45, 1.2, -2.6, 2.6)
	pas(z, "stal", -3.2, 3.2, 13.65, 1.2, -dl / 2, dl / 2)
	for _, s in { -1, 1 } do pas(z, "beton2", s * 3.2 - 0.4, s * 3.2 + 0.4, 14.05, 1.6, -dl / 2, dl / 2) end
	rurka(z, ROZ, -3.7, 14.75, 0, 0.3, 0.5, dl)
end
local function wagony(z) -- trzy wagony wzdłuż Z, 37 × 4 × 4.6, dół w zerze; przód z obu stron taki sam
	for i = -1, 1 do
		C.pudlo(z, { przod = "s_stal_4b", bok = "wagon", gora = "s_biel_4b" }, -2.1, 2.1, 0.5, 4.7, 12.3 * i - 5.8, 12.3 * i + 5.8)
		z:pret(S.granat, V3(0, 0.3, 12.3 * i), V3(3, 0.6, 9)):pret(S.stal, V3(0, 5, 12.3 * i), V3(2.4, 0.6, 7))
		if i < 1 then kostka(z, "granat", V3(0, 2.4, 12.3 * i + 6.15), V3(3, 3.4, 0.9)) end
	end
	for _, s in { -1, 1 } do -- nos: niższy schodek ze światłami
		local cf = KAT(0, if s > 0 then pi else 0, 0)
		kos(z, "biel", cf * CF(0, 2.5, -18.8), V3(3.8, 4, 1.4), "czolo")
		kos(z, "biel", cf * CF(0, 1.4, -19.9), V3(3.2, 1.8, 1))
		for _, x in { -1, 1 } do swiatlo(z, ZOLTY, cf * CF(x * 1, 1.5, -20.45), V3(0.7, 0.5, 0.3)) end
	end
end
local function peron(z, i) -- budynek na końcu wiaduktu: brama dla pociągu, zegar bez cyfr; przód w −Z, 14 × 8, wys. 28
	for _, s in { -1, 1 } do z:szesc({ bok = OKNA[if i == 1 then "z" else "c"], gora = "dach" }, min(s * 4, s * 8), max(s * 4, s * 8), 0, 24, -4, 4) end
	z:szesc({ bok = OKNA[if i == 1 then "z" else "c"], gora = "dach" }, -4, 4, 0, 12, -4, 4)
	pas(z, "beton", -8.6, 8.6, 23.6, 1.4, -4.6, 4.6)
	pas(z, "okna_r", -5, 5, 25, 2.25, -3, 3)
	kostka(z, "roz", V3(0, 27.7, 0), V3(11, 0.9, 7))
	kostka(z, "granat", V3(0, 18, 1), V3(8, 12, 2))
	for _, s in { -1, 1 } do rurka(z, CYJAN, s * 3.9, 19.2, -4.1, 0.4, 7.2, 0.4) end
	z:obszar("czolo", CF(0, 14.4, -0.1), 5.4, 5.6) -- w tunelu czeka drugi pociąg
	rurka(z, CYJAN, 0, 22.6, -4.1, 7.4, 0.4, 0.4)
end

---------------------------------------------------------------- drobiazgi
local function automat(z) -- napoje, 4.6 × 3.4, wys. 7.4
	kostka(z, "granat", V3(0, 0.3, 0), V3(4.2, 0.6, 3))
	kostka(z, "roz", V3(0, 3.8, 0), V3(4.6, 6.4, 3.4))
	z:obszar("automat", CF(0, 0.75, -1.76), 4.1, 6)
	kostka(z, "listwa_c", V3(0, 7.2, 0), V3(4.9, 0.6, 3.7))
end
local function latarnia(z) -- dwuramienna lampa uliczna, wys. 12
	kostka(z, "granat", V3(0, 0.6, 0), V3(2, 1.2, 2))
	kostka(z, "beton", V3(0, 5.6, 0), V3(0.8, 9, 0.8))
	kostka(z, "roz", V3(0, 3.2, 0), V3(1.1, 0.5, 1.1))
	kostka(z, "beton", V3(0, 10.4, 0), V3(6, 0.7, 0.9))
	for _, s in { -1, 1 } do rurka(z, if s > 0 then CYJAN else ROZ, s * 2.2, 9.85, 0, 1.8, 0.5, 0.8) end
	kostka(z, "beton", V3(0, 11.2, 0), V3(1.2, 1, 1.2))
end
local function skrzynia(z) -- skrzynki po napojach
	kostka(z, "czerw", V3(0, 0.8, 0), V3(2.6, 1.6, 2))
	kostka(z, "cyjan", V3(0.2, 2.3, 0.1), V3(2.4, 1.4, 1.9))
	kostka(z, "zolty", V3(2.5, 0.7, 0.4), V3(2, 1.4, 2))
end
local function kaluza(z, a, b) -- odbicie neonu na mokrej ulicy: schodkowe smugi, dł. 8
	for i, q in { { -1.5, -3, 0, a }, { -0.5, -4, 1.5, a }, { 0.5, -2.5, 3, a }, { 1.5, -3.5, -0.5, b }, { 1.5, 0.5, 2.5, b }, { -1.5, 1, 3.5, b } } do z:gladz(S[q[4]], q[1] - 0.35, q[1] + 0.35, q[2], q[3], 0.05) end
end
local function slupki(z) -- świecące pachołki przy bramce, wys. 2.2
	for i = -1, 1 do
		kostka(z, "granat", V3(i * 2.4, 0.8, 0), V3(1, 1.6, 1))
		kostka(z, if i == 0 then "cyjan" else "roz", V3(i * 2.4, 1.9, 0), V3(1.2, 0.6, 1.2))
	end
end
local function taksowka(z) -- latający samochód, przód w −Z, 4 × 9
	kostka(z, "zolty", V3(0, 0, 0), V3(4, 1.4, 9))
	kostka(z, "granat", V3(0, 1.3, 0.6), V3(3.4, 1.4, 4.6), "s_okna_c_4b")
	kostka(z, "zolty", V3(0, 2.2, 0.6), V3(3.2, 0.4, 4))
	for _, s in { -1, 1 } do
		rurka(z, CYJAN, s * 1.7, -0.95, 0, 0.8, 0.4, 7)
		rurka(z, BIALY, s * 1.3, 0.1, -4.6, 0.8, 0.5, 0.3)
		rurka(z, ROZ, s * 1.3, 0.1, 4.6, 0.8, 0.5, 0.3)
	end
end
local RYBA = { 1.2, 2.4, 3.2, 3.4, 3.2, 2.6, 1.6, 0.9 } -- promień sterowca co 3 study od pyska do ogona
local function sterowiec(z) -- sterowiec-ryba, pysk w −X, 28 × 9; środek w zerze
	for i, r in RYBA do
		kostka(z, if i % 3 == 0 then "biel" else "roz", V3(-13.5 + 3 * i, 0, 0), V3(3, 2 * r, 1.5 * r))
		kostka(z, if i % 3 == 0 then "biel" else "roz", V3(-13.5 + 3 * i, 0, 0), V3(2.94, 1.4 * r, 2 * r))
	end
	for _, s in { -1, 1 } do
		kos(z, "cyjan", CF(12.8, s * 2.2, 0) * KAT(0, 0, s * 0.6), V3(4.4, 2, 0.8)) -- ogon
		kostka(z, "granat", V3(-7.6, 0.8, s * 2.45), V3(1.4, 1.4, 0.4))
		kostka(z, "cyjan", V3(0, -0.6, s * 3.7), V3(3.4, 1.4, 1.2))
	end
	kostka(z, "cyjan", V3(-1, 4, 0), V3(6, 1.6, 0.8))
	kostka(z, "granat", V3(-2.6, -4.2, 0), V3(7, 1.8, 2.4), "s_okna_z_4b")
	rurka(z, CYJAN, -2.6, -5.3, 0, 6, 0.4, 1.4)
end

---------------------------------------------------------------- wzory i ustawienie
local DLT = (TZ1 - TZ0) / 5
function st.wzory(c)
	local b = c.b
	local function n(cien, dno) return { barwy = NEON, cien = cien or { 1, 1, 1 }, rozrzut = 0.02, dno = dno } end
	b("neonBramy", neon_bramy, n())
	b("holokot", holokot, n(nil, true))
	b("projektor", projektor, n({ 0.86, 1, 5 }))
	b("obrecz", obrecz, n())
	b("wiezaLapa", wiezaLapa, n({ 0.8, 1, 10 }))
	b("wiezaPilka", wiezaPilka, n({ 0.8, 1, 10 }))
	b("dom1", function(z) dom(z, "r", 20, "pion1", CYJAN) end, n({ 0.82, 1, 8 }))
	b("dom2", function(z) dom(z, "c", 16, "pion2", ROZ) end, n({ 0.82, 1, 8 }))
	b("budka1", function(z) budka(z, "znak_ryba", CYJAN, "listwa_c") end, n({ 0.84, 1, 5 }))
	b("budka2", function(z) budka(z, "znak_miska", ROZ, "listwa_r") end, n({ 0.84, 1, 5 }))
	for i = 1, 4 do b("wiezowiec" .. i, function(z) wiezowiec(z, i) end, n({ 0.62, 1, 30 })) end
	b("tor", function(z) tor(z, DLT) end, n({ 0.8, 1, 8 }))
	b("wagony", wagony, n(nil, true))
	for i = 1, 2 do b("peron" .. i, function(z) peron(z, i) end, n({ 0.8, 1, 10 })) end
	b("automat", automat, { cien = { 0.86, 1, 3 }, rozrzut = 0 })
	b("latarnia", latarnia, n({ 0.84, 1, 4 }))
	b("skrzynia", skrzynia, { cien = { 0.84, 1, 2 } })
	b("kaluza1", function(z) kaluza(z, "roz", "cyjan") end, c.PLASKO)
	b("kaluza2", function(z) kaluza(z, "cyjan", "zolty") end, c.PLASKO)
	b("slupki", slupki, { cien = { 0.84, 1, 1.5 } })
	b("taksowka", taksowka, n(nil, true))
	b("sterowiec", sterowiec, n(nil, true))
end
local WD, WB = { 6.6, 16, 6.6, 26 }, { 6.6, 7, 4.5, 12 } -- zasłony: kamienica, budka
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function rusza(n, f, sk) c.rusza(k.daj(n, f(0), sk), f) end -- stoi tam, gdzie zaczyna się ruch: daleki pas się nie rusza

	for _, x in { -1, 1 } do -- światła wejścia
		local x0, z0 = x * c.LD.PRZEJSCIE.x, c.LD.KROK + c.LD.PRZEJSCIE.luk
		Swiat.zaslona(k.daj("neonBramy", CF(x0, 0, z0) * KAT(0, pi, 0)).cz, { { V3(x0 - 13, -1, z0 - 2.6 + zl), V3(x0 + 13, 20, z0 + 2.6 + zl) } })
	end

	-- HOLOGRAM nad projektorem w lewym dalekim rogu
	local HX, HZ = -42.6, -42.5
	daj("projektor", HX, HZ, { sk = 0.8, cien = 12, wys = { 11, 7.5, 2, 9 } })
	local H = CF(HX, 8.2, HZ) * KAT(0, pi + 0.3, 0)
	local function plynie(t) return H * CF(0, 0.45 * sin(t * 1.1), 0) * KAT(0, 0.16 * sin(t * 0.5), 0) end
	local holo = k.daj("holokot", plynie(0), 0.76)
	c.rusza(holo, plynie)
	Swiat.zaslona(holo.cz, { { V3(HX - 11, 8, HZ - 8 + zl), V3(HX + 11, 28, HZ + 8 + zl) } })
	for i = 0, 1 do rusza("obrecz", function(t) -- pierścienie wędrują od projektora do brody kota i z powrotem
		return CF(HX, 6.6 + 1 * (1 + sin(t * 1.4 + i * pi)), HZ) * KAT(0, t * 0.4 * (1 - 2 * i), 0)
	end, 0.72 - 0.22 * i) end

	-- wieżowiec z piłką w prawym dalekim rogu, dom z łapką z lewej za trybuną
	daj("wiezaPilka", 43.5, -43, { sk = 0.9, kat = pi - 0.26, cien = 9, wys = { 9, 34, 9, 40 } })
	daj("wiezaLapa", -61.5, T(-13), { sk = 0.94, kat = -pi / 2 - 0.62 - 0.35, cien = 9, wys = { 10, 28, 10, 36 } })

	-- lewa strona: ulica ze sklepami
	daj("dom1", -61, T(9), { kat = -pi / 2 - 0.2, cien = 7, wys = WD })
	daj("dom2", -61.5, T(26), { kat = -pi / 2, cien = 7, wys = WD })
	daj("budka2", -56, T(41), { sk = 1.05, kat = -pi / 2 - 0.35, cien = 6, wys = WB })
	daj("budka1", -53, 74, { sk = 1.05, kat = pi + 0.5, cien = 6, wys = WB })
	-- prawa strona: budki, a za nimi wiadukt
	daj("budka2", 53, T(33), { sk = 1.05, kat = pi / 2 + 0.35, cien = 6, wys = WB })
	daj("budka1", 53, T(8), { sk = 1.05, kat = pi / 2 + 0.35, cien = 6, wys = WB })
	daj("budka2", 52, 74, { sk = 1.05, kat = pi - 0.5, cien = 6, wys = WB })
	for i = 0, 4 do
		local z = TZ0 + DLT * (i + 0.5)
		Swiat.zaslona(k.daj("tor", CF(TX, 0, z)).cz, { { V3(TX - 3.8, 12, z - DLT / 2 + zl), V3(TX + 3.8, 16.4, z + DLT / 2 + zl) } })
		c.cien(TX, z, 3, DLT / 2, 3, 0.3)
	end
	k.daj("peron1", CF(TX, 0, TZ1 - 1))
	k.daj("peron2", CF(TX, 0, TZ0 - 2) * KAT(0, pi, 0))
	local SR, AMP = (TZ0 + TZ1) / 2, (TZ1 - TZ0) / 2 - 26
	rusza("wagony", function(t) return CF(TX, 15.2, SR + AMP * max(-1, min(1, 1.35 * sin(t * 0.24 + 0.4)))) end) -- na końcach chwilę stoi

	for _, x in { -1, 1 } do
		-- przy wejściu
		daj("automat", x * 38.6, 83.4, { sk = 1.05, kat = pi + x * 0.12, cien = 2.6, wys = { 2.6, 7.4, 0, 7.4 } })
		daj("latarnia", x * 44.5, 66, { kat = x * 0.3, cien = 1.6, wys = { 1, 9, 3, 12 } })
		daj("latarnia", x * 46, -24, { kat = x * 1.2, cien = 1.6, wys = { 1, 9, 3, 12 } })
		daj("skrzynia", x * 40.4, 70.6, { kat = x, cien = 1.8, male = true })
		daj("kaluza1", x * 38.4, 77.4, { sk = 1.2, male = true })
		daj("kaluza2", x * 47, 60.6, { sk = 1.2, kat = x * 0.4, male = true })
		daj("kaluza1", x * 13.6, -44, { kat = pi / 2, male = true })
		-- przy bramce
		for i, q in { { 30.5, -38.6 }, { 30.5, -49 } } do daj("slupki", x * q[1], q[2], { kat = pi / 2, cien = 1.6, male = true }) end
		daj("automat", x * 38.4, -27, { kat = pi - x * 0.5, cien = 2.6, wys = { 2.6, 7.4, 0, 7.4 } })
		daj("kaluza2", x * 37.4, -36, { sk = 1.1, male = true })
	end
	daj("skrzynia", -48, T(8), { sk = 1.1, kat = 2, cien = 1.8 })
	daj("skrzynia", 48, T(20), { sk = 1.1, kat = 1, cien = 1.8 })

	-- za murem: wieżowce stoją we mgle
	for i, q in { -- x, z, wzór, skala, dno
		{ -92, -44, 3, 1.15, -16 }, { -90, -8, 1, 1.05, -14 }, { -96, 26, 2, 1.1, -18 }, { -90, 58, 4, 0.95, -18 }, { -94, 86, 1, 1, -18 },
		{ -128, -30, 4, 1.7, -26 }, { -134, 24, 1, 1.6, -26 }, { -126, 72, 3, 1.7, -22 },
		{ 92, -46, 1, 1.15, -14 }, { 94, -12, 4, 1.05, -16 }, { 90, 22, 3, 1.1, -14 }, { 96, 54, 1, 1, -18 }, { 90, 84, 2, 0.95, -16 },
		{ 130, -30, 2, 1.7, -24 }, { 134, 34, 4, 1.6, -26 }, { 126, 76, 1, 1.5, -26 },
	} do k.daj("wiezowiec" .. q[3], CF(q[1], q[5], q[2]) * KAT(0, (if q[1] < 0 then -pi / 2 else pi / 2) + 0.5 * (los(i, 2, 5) - 0.5), 0), q[4]) end

	-- w powietrzu: taksówki krążą nad domami, nad miastem pływa sterowiec
	for i, q in { { -78, 25, 70 }, { 82, 27, 64 }, { -84, 33, 58 } } do
		rusza("taksowka", function(t) -- długi owal wzdłuż pasa
			local a = (0.16 + 0.03 * i) * t * (if i % 2 == 0 then -1 else 1) + i * 2.1
			local zn = if i % 2 == 0 then -1 else 1
			return CF(q[1] + 7 * cos(a), q[2] + sin(t * 0.9 + i), PZ + q[3] * sin(a)) * KAT(0, math.atan2(7 * sin(a) * zn, -q[3] * cos(a) * zn), 0)
		end)
	end
	rusza("sterowiec", function(t) return CF(70 + 8 * sin(t * 0.09), 43 + 1.6 * sin(t * 0.4), -20 + 16 * cos(t * 0.09)) * KAT(0, 0.35 + 0.2 * sin(t * 0.09), 0.04 * sin(t * 0.5)) end, 1.1)
	local barwy = c.s.barwy -- neony nie gasną w nastroju „noc”
	for i = #barwy, 1, -1 do if barwy[i].p.Material == Enum.Material.Neon then table.remove(barwy, i) end end
end
return st
