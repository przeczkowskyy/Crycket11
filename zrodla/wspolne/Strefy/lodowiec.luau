--!optimize 2
-- PAS 7, AURORA GLACIER Z KLOCKÓW: lodowa noc z zorzą. Z daleka poznaje się go po lodowym zamku: dwa skrzydła z kryształowymi iglicami stoją na skałach po obu stronach bramki,
-- z murów spadają zamarznięte wodospady, a nad horyzontem falują zielona i fioletowa wstęga zorzy. Za trybunami lodowe tarasy ze śniegiem, igla ze światłem w środku, choinki, koty z lodu;
-- przy wejściu dwa zamarznięte stawy (na jednym bałwan kot łowi ryby). Ściany to lodowiec z okapami śniegu, za nimi wyższe klify i blade szczyty.
-- Kraina jest nocna przez niebo: śnieg i murawa zostają jasne. Murawa jest błękitna (nie turkusowa jak na CORAL COVE), więc rudy kotek i białe linie odcinają się na telefonie.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local E = require(Wspolne:WaitForChild("Siatki")).E -- barwa z ekranu → barwa Neonu
local C = require(script.Parent.Czesci)
local Swiat = require(script.Parent.Parent.Swiat)
local Mi = require(script.Parent.Parent:WaitForChild("Mieszanka")).zestaw(require(script.Parent.Parent:WaitForChild("MieszankaAtlasLodowiec")), "rbxassetid://71856001882868", "rbxassetid://130037116222518", "rbxassetid://106058736381454")
local S = Mi.B
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local pi, abs, max, min, floor, sqrt, sin, cos = math.pi, math.abs, math.max, math.min, math.floor, math.sqrt, math.sin, math.cos
local los, DX, DZ, T = C.los, C.DX, C.DZ, C.T -- DX, DZ, T: miejsca ozdób przy większym boisku (opis: Boisko.luau)
local LODOWY, BIALY = E(RGB(130, 238, 255)), E(RGB(236, 248, 255))
local NEON = { neon = { RGB(255, 255, 255), Enum.Material.Neon } } -- barwę Neonu niosą wierzchołki
local SPOD = RGB(150, 150, 190)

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
local SNIEG = { gora = "snieg" }
local SPODEM = { gora = "snieg", spod = true }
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

---------------------------------------------------------------- ziemia: śnieg, przy wejściu z obu stron zamarznięty staw
local STAW = { x = 51, z = 55 + DZ, rx = 11.5, rz = 8.5 }
local function wStaw(x, z) -- ile studów w głąb lodu; ujemne: śnieg
	local a, b = abs(abs(x) - STAW.x) / STAW.rx, abs(z - STAW.z) / STAW.rz
	return (1 - max(a, b, 0.7 * (a + b))) * 9 + 0.8 * sin(x * 0.6 + z * 0.35)
end
local st = {
	Mi = Mi, ziemia = RGB(214, 228, 246), cien = RGB(30, 52, 120), linie = RGB(255, 255, 255), biel = S.snieg, flaga = S.mieta,
	odmiany = { snieg = { "sn1", "sn1", "sn2", "sn1", "sn3", "sn1" }, szron = { "szron" }, staw = { "staw1", "staw1", "staw2" } },
	trybuna = { S.lilia2, S.lilia },
	sciezka = { S.granat, S.krysz }, szyld = { y = 13.2, z = -3, m = 0.24, rama = S.zamek, rama2 = S.zamek },
}
function st.pole(x, z)
	local d = wStaw(x, z)
	return if d < 0 then "snieg" elseif d < 1.3 then "szron" else "staw"
end
function st.slupek(z, q) -- pal ze śnieżną czapką
	kostka(z, "drewno", 0, 0.95, q, 1.05, 1.9, 1.05)
	kostka(z, "snieg", 0, 2.12, q, 1.35, 0.5, 1.35)
end
function st.przeslo(z, q, dl) kostka(z, "deski", 0, 1.3, q, 0.55, 0.8, dl - 0.9) end

---------------------------------------------------------------- ściana lodowca ze śnieżnym okapem; na granicy pasów lodowa latarnia
local GRZBIET = { { 3, 3, 4, 4, 4, 3, 3, 2, 2 }, { 2, 3, 3, 5, 5, 4, 4, 3, 3 } } -- ile klocków w górę
function st.mur(z, i)
	z:bryla(function(x, y, w)
		local h, e = GRZBIET[i][floor(x) + 6], floor(y / 3)
		if w > 1 then h = min(h, 3) end
		if w < 0 then h -= 2 end -- niższy próg od strony boiska
		if e >= h then return nil end
		return if e == h - 1 then S.okap elseif e == 0 then S.lod2 else S.lod
	end, -5, 4, 0, 15, -1, 2, { gladki = true, wzdluz = "x", szer = 3 })
end
local function pylon(z, h) -- wspólny słup latarni i zamkowej wieżyczki granicy: cokół, trzon z proporcami, lampa, śnieżny dach; h: wysokość trzonu
	kostka(z, "okap_z", 0, 0.9, 0, 5.2, 1.8, 5.2, SNIEG)
	local n = max(1, math.round(h / 2.4))
	for i = 1, n do kostka(z, "zamek", 0, 1.8 + h * (i - 0.5) / n, 0, 3.9, h / n, 3.9) end
	kostka(z, "okap_z", 0, h + 2.4, 0, 5, 1.2, 5, SPODEM)
	C.pudlo(z, { bok = "szyba", gora = false }, -1.7, 1.7, h + 3, h + 6, -1.7, 1.7)
	kostka(z, "okap_z", 0, h + 6.7, 0, 4.8, 1.4, 4.8, SPODEM)
	kostka(z, "snieg", 0, h + 7.8, 0, 3, 0.8, 3)
end
function st.wieza(z)
	pylon(z, 9.6)
	for e = 0, 1 do z:obraz("proporzec", KAT(0, e * pi, 0) * CF(0, 3.2, -2.02), { skala = 0.62 }) end
	kostka(z, "krysz", 0, 19, 0, 1.5, 2, 1.5)
	kostka(z, "krysz_j", 0, 20.5, 0, 0.8, 1, 0.8)
end

---------------------------------------------------------------- kryształy: x, z, wysokość, grubość, pochylenie
local KEPA = { { 0, 0, 5.6, 2, 0, 0 }, { -1.9, -0.3, 3.8, 1.5, 0, 0.26 }, { 1.8, 0.3, 4.3, 1.6, 0, -0.2 }, { 0.5, -1.7, 2.5, 1.3, 0.26, -0.08 }, { -0.7, 1.7, 2.9, 1.4, -0.24, 0.06 } }
local function krysztaly(z, a, b, cf0, m, ile) -- wys. 7,5; ile: tylko pierwsze kryształy z listy
	cf0, m = cf0 or CF(), m or 1
	for i = 1, ile or #KEPA do
		local q = KEPA[i]
		local cf, n = cf0 * CF(q[1] * m, 0, q[2] * m) * KAT(q[5], 0, q[6]), if i % 2 == 0 then b else a
		local h, g = q[3] * m, q[4] * m
		kos(z, n, cf * CF(0, h / 2 - 0.2 * m, 0), V3(g, h, g))
		kos(z, n, cf * CF(0, h * 1.09 - 0.2 * m, 0), V3(g * 0.62, h * 0.18, g * 0.62))
		kos(z, "krysz_j", cf * CF(0, h * 1.24 - 0.2 * m, 0), V3(g * 0.3, h * 0.12, g * 0.3))
	end
end

---------------------------------------------------------------- łuk wejściowy: kamienne nogi z proporcem i lodowymi oknami, belka z soplami, nad rogami kryształy, nad szyldem śnieżynka
function st.brama(z)
	for _, s in { -1, 1 } do
		local x = s * 6.7
		kostka(z, "okap", x, 1, 0, 5.4, 2, 5.4, SNIEG)
		for i = 0, 2 do kostka(z, "zamek", x, 3.2 + 2.4 * i, 0, 4, 2.4, 4) end
		for _, e in { -1, 1 } do -- z boków jasny lód, z przodu i z tyłu proporzec
			kostka(z, "krysz", x + e * 1.75, 5.2, 0, 1.1, 5.2, 2.2)
			z:obraz("proporzec", CF(x, 2.9, e * 2.06) * KAT(0, if e < 0 then 0 else pi, 0), { skala = 0.68 })
		end
		kostka(z, "okap_z", x, 8.95, 0, 5.4, 1.2, 5.4, SPODEM)
		krysztaly(z, "krysz", "lod", CF(s * 9.3, 16.4, 0) * KAT(0, if s > 0 then 0.3 else pi - 0.3, 0), 0.72, 5)
	end
	for i = 0, 5 do
		local x = -8.75 + 3.5 * i
		kostka(z, "zamek", x, 10.65, 0, 3.5, 2.2, 4.4, if i > 0 and i < 5 then { spod = true } else nil)
		kostka(z, "zamek", x, 12.85, 0, 3.5, 2.2, 4)
		kostka(z, "zamek", x, 14.75, 0, 3.5, 1.6, 4)
		kostka(z, "okap", x * 1.04, 16.1, 0, 3.64, 1.3, 5, SPODEM)
	end
	kostka(z, "snieg", 0, 17.05, 0, 9, 0.7, 3.6)
	kostka(z, "snieg", 0, 17.65, 0, 5, 0.6, 2.8)
end
local function latarnia(z) -- słup przy wejściu z kępą kryształów, wys. 14
	pylon(z, 6.4)
	for e = 0, 1 do z:obraz("proporzec", KAT(0, e * pi, 0) * CF(0, 2.6, -2.02), { skala = 0.68 }) end
	krysztaly(z, "krysz", "lod", CF(3.4, 0, -2) * KAT(0, 0.5, 0), 0.62, 4)
end

---------------------------------------------------------------- zamek: jedno skrzydło (symetryczne, więc to samo stoi po obu stronach), przód w −Z, 36 × 20 studów, wys. 36
local function iglica(z, x, y, w, sr, n, h) -- kryształowy dach wieży: n stopni po h
	for i = 0, n - 1 do krag(z, if i % 2 == 0 then "krysz" else "lod", CF(x, y + h * (i + 0.5), w), sr * (1 - i / n), h) end
	swiatlo(z, LODOWY, CF(x, y + h * n + 0.6, w), V3(0.8, 1.6, 0.8))
end
local function baszta(z, x, y, w, sr, n, okno, stopni, h) -- wieża o boku sr z n ścian-obrazków; okno: na którym piętrze są okna
	local p = sr * 1.125
	for i = 0, n - 1 do C.pudlo(z, { bok = if i == okno then "wieza_o" else "wieza_g", gora = false }, x - sr / 2, x + sr / 2, y + p * i, y + p * (i + 1), w - sr / 2, w + sr / 2) end
	local g = y + p * n
	kostka(z, "okap_z", x, g + 0.7, w, sr + 1.6, 1.8, sr + 1.6, SPODEM)
	for _, a in { -1, 1 } do for _, b in { -1, 1 } do kostka(z, "zamek", x + a * (sr / 2 + 0.2), g + 2.1, w + b * (sr / 2 + 0.2), sr * 0.24, 1.1, sr * 0.24, SNIEG) end end
	iglica(z, x, g + 1.6, w, sr * 0.92, stopni, h)
end
local SKALA = { 2, 2, 3, 3, 2, 2, 3, 3, 3 } -- brzeg skały pod zamkiem: ile pól od środka w głąb zostaje, idąc wzdłuż X
local function zamek(z)
	z:bryla(function(x, y, w)
		local a, e = abs(x), floor(y / 3)
		local h = if a > 8 then 1 elseif a > 6 then 2 else 3
		if w < -3 then h -= SKALA[floor(a) + 1] - 1 elseif w < -2 then h -= (floor(a) % 3 == 1) and 1 or 0 end
		if e >= h then return nil end
		return if e == h - 1 then S.okap elseif e == 0 then S.lod2 else S.lod
	end, -9, 9, 0, 9, -5, 5, { gladki = true, wzdluz = "x" })
	for _, x in { -1, 1 } do z:obszar("wodospad", CF(x * 7.4, 0, -6.15), 5.2, 6.2) end
	local Y = 6.7
	C.pudlo(z, { przod = "portal", bok = "wieza_g", gora = false }, -3.6, 3.6, Y, Y + 8.6, -5.4, 0) -- brama
	kostka(z, "okap_z", 0, Y + 9.3, -3, 8.6, 1.6, 6, SPODEM)
	kostka(z, "snieg", 0, Y + 10.4, -3.4, 4.6, 0.8, 4)
	for _, x in { -1, 1 } do -- mury
		C.pudlo(z, { przod = "wieza_g", bok = "wieza_g", gora = false }, min(x * 3.6, x * 9.6), max(x * 3.6, x * 9.6), Y, Y + 6.4, -3.2, 3)
		kostka(z, "okap_z", x * 6.6, Y + 6.9, -0.4, 6.4, 1.4, 6.8, SPODEM)
		baszta(z, x * 7.6, Y, 3.4, 5, 2, 1, 4, 1.9)
		baszta(z, x * 12.6, Y - 2.3, -1.4, 4.2, 2, 1, 3, 1.8)
	end
	baszta(z, 0, Y, 3.6, 7.4, 2, 1, 5, 2.1)
end

---------------------------------------------------------------- tarasy z lodu: trzy kawałki 36 × 28 studów, za trybuną (−X) nisko, przy ścianie (+X) wyżej; trzeci prawie płaski, bo leży przy stawie
local WZGORZA = { -- { x, z, promień, ile klocków w górę }, pola
	{ { 2, 0, 6.6, 3 }, { -5, -4, 2.6, 1 } },
	{ { 4.5, -2, 5.6, 4 }, { -3.4, 3, 4, 2 } },
	{ { 7.5, -5, 3.6, 3 }, { 8, 5, 2.6, 2 } },
}
local function wysoko(i, x, z) -- ile klocków leży w tym polu
	local h = if i == 3 then (if x > 7.5 then 1 else 0) elseif x > 7 then 2 elseif x > 5 then 1 else 0
	if abs(z) > 6 then return h end
	for _, q in WZGORZA[i] do
		local r = max(abs(x - q[1]), abs(z - q[2]), 0.72 * (abs(x - q[1]) + abs(z - q[2]))) + 0.4 * sin(floor(x) * 2.1 + floor(z) * 1.3 + i)
		h = max(h, floor(q[4] * min(1, 1.5 * (1 - r / q[3])) + 0.75))
	end
	return h
end
local function taras(z, i)
	z:bryla(function(x, y, w)
		local n, e = wysoko(i, x, w), floor(y / 3)
		return if e >= n then nil elseif e == n - 1 then S.okap elseif e == 0 and n > 2 then S.lod2 else S.lod
	end, -9, 9, 0, 12, -7, 7, { gladki = true })
	if i == 2 then z:obszar("wodospad", CF(-0.1, 0, -3.4) * KAT(0, pi / 2, 0), 5, 8.8) end
end
local TARASY = { { 1, 1, 0 }, { 1, 2, 28 }, { 1, 3, 56 }, { -1, 2, 0 }, { -1, 1, 28 }, { -1, 3, 56 } } -- strona, który kawałek, środek z

---------------------------------------------------------------- choinka, iglo, bałwan kot, kot z lodu, drobiazgi
local PIETRA = { { 9.4, 2.4 }, { 8, 2.3 }, { 6.4, 2.2 }, { 4.6, 2.1 }, { 2.6, 2 } }
local function choinka(z) -- wys. 16
	kostka(z, "drewno", 0, 1.8, 0, 1.8, 3.6, 1.8)
	local y = 2.8
	for i, q in PIETRA do
		krag(z, "galaz", CF(0, y + q[2] / 2, 0) * KAT(0, i * 0.5, 0), q[1], q[2], SPODEM)
		y += q[2] + 0.1
	end
	kostka(z, "snieg", 0, y + 0.5, 0, 1.2, 1.2, 1.2)
end
local function iglo(z) -- średnica 13, wys. 7,5; wejście w −Z
	for i, q in { { 6.5, 2.2 }, { 6.1, 1.9 }, { 5, 1.6 }, { 3.5, 1.2 } } do
		z:walec(S.cegla, -0.5, ({ 0, 2.2, 4.1, 5.7 })[i] / 0.75, -0.5, q[2] / 0.75, q[1], true)
	end
	kostka(z, "snieg", 0, 7.2, 0, 3.4, 0.6, 3.4)
	kostka(z, "cegla", 0, 2, -6.8, 4.6, 4, 3.4, { gora = "snieg", przod = "wejscie" })
	kostka(z, "snieg", 0, 4.25, -6.8, 5.2, 0.6, 3.8, { spod = true })
end
local function balwan(z) -- bałwan kot, przód w −Z, wys. 8
	krag(z, "snieg2", CF(0, 1.5, 0), 5, 3)
	krag(z, "snieg", CF(0, 3.6, 0), 3.9, 1.4)
	kostka(z, "mieta", 0, 4.3, 0, 3.6, 0.7, 3.4)
	kostka(z, "mieta", 1.1, 3.3, -1.95, 0.9, 1.9, 0.4)
	kostka(z, "snieg", 0, 6, 0, 4.2, 3, 3.4, { przod = "balwan", spod = true })
	for _, s in { -1, 1 } do
		kostka(z, "snieg", s * 1.4, 8, 0.2, 1.2, 1.1, 0.9)
		kos(z, "drewno", CF(s * 2.9, 3.5, 0) * KAT(0, 0, s * 0.5), V3(2.4, 0.35, 0.35))
		kostka(z, "wegiel", 0, 2 + s * 0.6, -2.4, 0.5, 0.5, 0.4)
	end
end
local function lodkot(z) -- siedzący kot z lodu na cokole, przód w −Z, wys. 13
	kostka(z, "okap_z", 0, 1, 0, 7, 2, 6.4, SNIEG)
	kostka(z, "krysz", 0, 4.4, 0.5, 4.6, 4.8, 3.8)
	kostka(z, "krysz_j", 0, 4.2, -1.55, 2.6, 3.6, 0.5)
	kostka(z, "krysz", 0, 8.9, -0.2, 6, 4.4, 4.6, { przod = "lodkot", spod = true })
	for _, s in { -1, 1 } do
		kostka(z, "krysz", s * 2.1, 11.9, 0, 1.7, 1.6, 1.3)
		kostka(z, "fiol", s * 2.1, 11.7, -0.7, 0.8, 0.9, 0.2)
		kostka(z, "krysz", s * 1.4, 2.7, -1.7, 1.6, 1.4, 1.8)
	end
	kos(z, "lod", CF(2.9, 4.4, 2) * KAT(0, 0, -0.35), V3(1.2, 4.4, 1.2))
end
local function wedka(z) -- przerębel, stołek, wędka i złowiona ryba; kotek siada przy −X
	kostka(z, "lod2", 0, 0.06, 0, 2.6, 0.12, 2.6)
	for e = 0, 3 do kos(z, "snieg", KAT(0, e * pi / 2, 0) * CF(0, 0.2, -1.6), V3(3.6, 0.45, 0.7)) end
	kos(z, "deski", CF(-1.7, 2.9, 0) * KAT(0, 0, -0.9), V3(0.25, 4.6, 0.25))
	kostka(z, "snieg", 0.15, 2.3, 0, 0.08, 4.2, 0.08)
	kostka(z, "drewno", 2.8, 0.8, 1.4, 1.7, 1.6, 1.7) -- wiaderko
	kos(z, "pomar", CF(2.8, 1.9, 1.4) * KAT(0, 0.5, 0.35), V3(0.6, 1.5, 1))
	kos(z, "krysz", CF(3.2, 1.8, 1.2) * KAT(0, -0.4, -0.3), V3(0.6, 1.3, 0.9))
end
local function sanki(z) -- długość 6, przód w −Z
	for _, x in { -1, 1 } do
		kostka(z, "czerw", x * 1.2, 0.35, 0.3, 0.35, 0.35, 6)
		kos(z, "czerw", CF(x * 1.2, 1, -3.1) * KAT(0.5, 0, 0), V3(0.35, 1.7, 0.35))
		for _, w in { -1.4, 1.6 } do kostka(z, "drewno", x * 1.2, 0.85, w, 0.4, 0.8, 0.4) end
	end
	for i = -1, 1 do kostka(z, "deski", i * 1.05, 1.4, 0.2, 0.95, 0.35, 5, { spod = true }) end
	kostka(z, "granat", 0, 2.4, 1, 2, 1.7, 2)
	kostka(z, "mieta", 0, 2.42, 1, 0.5, 1.76, 2.06)
	kostka(z, "fiol", -0.2, 2.1, -1.2, 1.5, 1.1, 1.5)
end
local function zaspa(z) -- kopiec śniegu 8 × 5, wys. 2
	kostka(z, "snieg2", 0, 0.45, 0, 8, 0.9, 4.6, SNIEG)
	kostka(z, "snieg2", 0.7, 1.2, 0.3, 5, 0.8, 3.2, SNIEG)
	kostka(z, "snieg", -2.6, 1, 0.8, 1.8, 0.7, 1.7)
end

---------------------------------------------------------------- dookoła: klify za ścianami, szczyty, gwiazdy, zorza, padający śnieg
local GRAN = { 7, 9, 9, 9, 7, 7, 8, 8, 5, 5 }
local function klif(z) -- 20 × 21 × 8 studów (na mapie dwa razy większy), przód w −Z; dwa zamarznięte wodospady
	z:bryla(function(x, y, w)
		local i, e = floor(x) + 6, floor(y / 3)
		local h = GRAN[i] - (if w < -1 and i ~= 3 and i ~= 8 then 4 else 0) -- jeden szeroki próg, żeby z daleka było spokojnie
		if e >= h then return nil end
		return if e == h - 1 then S.okap elseif e > 5 then S.lod else S.lod2
	end, -5, 5, 0, 27, -2, 2, { gladki = true, wzdluz = "x", maks = 5 })
	z:obszar("wodospad", CF(-7, 0, -4.1), 2, 19.4):obszar("wodospad", CF(5, 0, -4.1), 2, 17.2)
end
local function szczyt(z) -- blada góra, 24 studów szerokości, wys. 27 (na mapie 3–4 razy większa)
	z:bryla(function(x, y, w)
		local e = floor(y / 3)
		local r = max(abs(x), abs(w), 0.7 * (abs(x) + abs(w))) + 0.7 * sin(floor(x) * 1.9 + floor(w) * 1.1)
		if r > 6.4 * (1 - e / 10.5) then return nil end
		return if e > 5 or (e > 3 and (floor(x) + floor(w)) % 3 == 0) then S.snieg2 else S.dal
	end, -6, 6, 0, 36, -6, 6, { gladki = true })
end
local function gwiazdy(z) -- pojedyncze piksele i krzyżyki na kuli o promieniu 540, przodem do boiska
	z.w = "neon"
	for i = 1, 110 do
		local a = if i <= 60 then (los(i, 1, 7) - 0.5) * 2.4 else los(i, 1, 7) * 2 * pi
		local e = if i <= 60 then 0.06 + 0.42 * los(i, 2, 7) ^ 1.3 else 0.08 + 1.1 * los(i, 2, 8)
		local cf = KAT(0, a, 0) * KAT(e, 0, 0) * CF(0, 0, -540) * KAT(0, pi, 0)
		local m = 1.5 + 1.8 * los(i, 3, 7) ^ 3
		if i % 5 == 0 then z:obszar("mp", cf * CF(0, -m / 2, 0), 3 * m, m, BIALY):obszar("mp", cf * CF(0, m / 2, 0), m, m, BIALY):obszar("mp", cf * CF(0, -1.5 * m, 0), m, m, BIALY) else z:obszar("mp", cf, m, m, if i % 3 == 0 then LODOWY else BIALY) end
	end
	z.w = ""
end
-- zorza: zasłona z kolumn światła na kuli o promieniu 520; dolny brzeg faluje i jest najjaśniejszy, ku górze barwy schodzą w niebo
local ZORZE = { -- barwy, gdzie dolny brzeg (radiany nad horyzontem), nachylenie, wysokość, faza
	{ "z", 0.075, 0.03, 0.17, 0.4 }, { "v", 0.16, -0.06, 0.2, 2.3 }, { "z", 0.30, 0.05, 0.22, 4.4 },
}
local PASMA = { 0.07, 0.17, 0.22, 0.26, 0.28 } -- jaką część wysokości zajmuje każdy ton
local function zorza(z, nr)
	local q = ZORZE[nr]
	local K, R = 0.02, 520 - 6 * nr
	for i = -62, 62 do
		Mi.oddech()
		local a = i * K -- rośnie w lewo
		local brzeg = q[2] + q[3] * a + 0.035 * sin(a * 4.1 + q[5]) + 0.018 * sin(a * 9.7 + q[5] * 2)
		local sila = min(1, (1.26 - abs(a)) * 3) * (0.62 + 0.38 * sin(a * 5.3 + q[5] * 1.7)) -- miejscami zasłona rzednie i jest niższa
		local e, h = floor(brzeg / 0.008) * 0.008, q[4] * max(0.12, sila) * (0.78 + 0.44 * los(i, nr, 3))
		for t, cz in PASMA do
			local d = h * cz
			if not (t == 1 and sila < 0.4) then z:obszar(q[1] .. t, KAT(0, a, 0) * KAT(e, 0, 0) * CF(0, 0, -R) * KAT(0, pi, 0), K * R * cos(e) + 0.15, d * R + 0.15) end
			e += d
		end
	end
end
local SPADA = 32 -- co tyle studów wzór śniegu się powtarza
local function platki(z) -- śnieg nad tarasami: 34 × 64 × 130 studów, dwa takie same piętra
	for i = 1, 46 do
		local cf, m = CF((los(i, 1, 4) - 0.5) * 34, los(i, 2, 4) * SPADA, (los(i, 3, 4) - 0.5) * 130) * KAT(0, los(i, 4, 4) * 3, 0), 0.32 + 0.22 * los(i, 5, 4)
		for p = 0, 1 do for e = 0, 1 do z:obszar("mp", CF(0, p * SPADA, 0) * cf * KAT(0, e * pi, 0), m, m, RGB(255, 255, 255)) end end
	end
end

---------------------------------------------------------------- wzory i ustawienie
function st.wzory(c)
	local b = c.b
	local MALE = { cien = { 0.84, 1, 3 } }
	b("latarnia", latarnia, { cien = { 0.84, 1, 6 } })
	b("zamek", zamek, { cien = { 0.82, 1, 8 }, rozrzut = 0.03, barwy = NEON })
	for i = 1, 3 do b("taras" .. i, function(z) taras(z, i) end, { cien = { 0.84, 1, 7 }, rozrzut = 0.04 }) end
	b("choinka", choinka, { cien = { 0.78, 1, 9 } })
	b("iglo", iglo, { cien = { 0.86, 1, 4 } })
	b("balwan", balwan, { cien = { 0.88, 1, 4 } })
	b("lodkot", lodkot, { cien = { 0.84, 1, 5 } })
	b("wedka", wedka, MALE)
	b("sanki", sanki, MALE)
	b("zaspa", zaspa, { cien = { 0.94, 1, 1.5 } })
	b("krysz1", function(z) krysztaly(z, "krysz", "lod") end, { cien = { 0.84, 1, 4 } })
	b("krysz2", function(z) krysztaly(z, "fiol", "krysz") end, { cien = { 0.84, 1, 4 } })
	b("klif", klif, { cien = { 0.86, 1, 14 }, rozrzut = 0.05 })
	b("szczyt", szczyt, { cien = { 0.9, 1, 18 }, rozrzut = 0.05 })
	b("gwiazdy", gwiazdy, { cien = { 1, 1, 1 }, barwy = NEON })
	for i = 1, #ZORZE do b("zorza" .. i, function(z) zorza(z, i) end, { cien = { 1, 1, 1 }, zGory = true }) end
	b("platki", platki, { cien = { 1, 1, 1 }, zGory = true })
end
local WCH, WIG, WKR, WLK = { 1.2, 3, 5, 16 }, { 6.5, 6, 3.6, 7.5 }, { 3, 4.5, 2, 7.5 }, { 3.6, 6, 3.2, 13 } -- zasłony: choinka, iglo, kryształy, kot z lodu
function st.buduj(c)
	local k, daj, zl = c.k, c.daj, c.zl
	local function choinka_(x, z, sk, y) daj("choinka", x, z, { sk = sk, y = y, kat = x + z, cien = if y then nil else 4, wys = WCH }) end
	local function krysz(i, x, z, sk, kat, y) daj("krysz" .. i, x, z, { sk = sk, kat = kat, y = y, cien = if y then nil else 3, wys = WKR }) end

	-- zamek: skrzydła po obu stronach bramki
	for _, x in { -1, 1 } do
		local X, Z = x * 53.4, -42.6
		Swiat.zaslona(k.daj("zamek", CF(X, 0, Z) * KAT(0, pi, 0)).cz, { { V3(X - 18, 0, Z - 10 + zl), V3(X + 18, 15, Z + 10 + zl) }, { V3(X - 11, 15, Z - 7 + zl), V3(X + 11, 36, Z + 3 + zl) } })
		c.cien(X, Z, 16, 8, 5, 0.34)
		daj("lodkot", x * (32.6 + DX), -28.6, { sk = 0.62, kat = pi - x * 0.5, cien = 3.4, wys = WLK })
		krysz(if x > 0 then 1 else 2, x * 71, -27, 1.1, x)
	end

	-- tarasy, a na nich igla, choinki i kryształy (miejsce w polach kawałka)
	local function na(q, x, z) return q[1] * (55 + 2 * x), C.taras(q[3]) + q[1] * 2 * C.TZ * z, 2.25 * wysoko(q[2], x + 0.01, z + 0.01) end
	for _, q in TARASY do
		k.daj("taras" .. q[2], CF(q[1] * 55, 0, C.taras(q[3])) * KAT(0, if q[1] < 0 then pi else 0, 0), V3(1, 1, C.TZ))
		c.cien(q[1] * (if q[2] == 3 then 70 else 58), C.taras(q[3]), if q[2] == 3 then 3 else 10, 11, 5, 0.26)
	end
	for i, q in { -- kawałek, x, z, wzór, skala
		{ 1, 2, 0, "iglo", 1 }, { 1, 6.4, -4.6, "choinka", 1.05 }, { 1, 7.4, 4.4, "choinka", 0.85 }, { 1, -4, 5, "krysz1", 0.8 }, { 1, -5, -4, "balwan", 0.8 },
		{ 2, 4.5, -2, "lodkot", 1.05 }, { 2, -3.4, 3, "choinka", 0.95 }, { 2, 7.6, 4.6, "choinka", 1.1 }, { 2, -4, -4.6, "krysz2", 0.8 },
		{ 3, 7.5, -5, "choinka", 1 }, { 3, 8, 5, "choinka", 0.8 },
		{ 4, 4.5, -2, "lodkot", 1.05 }, { 4, -3.4, 3, "choinka", 0.95 }, { 4, 7.6, 4.6, "choinka", 1.1 }, { 4, -4, -4.6, "krysz2", 0.8 },
		{ 5, 2, 0, "iglo", 1 }, { 5, 6.4, 4.6, "choinka", 1.05 }, { 5, 7.4, -4.4, "choinka", 0.85 }, { 5, -4, 5, "krysz1", 0.8 }, { 5, -5, -4, "balwan", 0.8 },
		{ 6, 7.5, -5, "choinka", 1 }, { 6, 8, 5, "choinka", 0.8 },
	} do
		local s = TARASY[q[1]][1]
		local x, z, y = na(TARASY[q[1]], q[2], q[3])
		if q[4] == "choinka" then choinka_(x, z, q[5], y)
		elseif q[4] == "iglo" or q[4] == "lodkot" or q[4] == "balwan" then -- przodem do boiska i trochę do gracza
			daj(q[4], x, z, { y = y, sk = q[5], kat = s * (pi / 2 + (if q[4] == "iglo" then 0.45 else 0.6)), wys = if q[4] == "iglo" then WIG elseif q[4] == "lodkot" then WLK else nil })
		else krysz(tonumber(string.sub(q[4], 6)), x, z, q[5], i, y) end
	end

	for _, x in { -1, 1 } do
		-- wejście: latarnia, choinki, zaspy, kryształy
		daj("latarnia", x * (32.6 + DX), 60 + DZ, { sk = 0.9, kat = if x > 0 then pi else pi / 2, cien = 3.4, wys = { 2.7, 9, 2.6, 15 } })
		choinka_(x * 65.5, 67 + DZ, 1.05)
		choinka_(x * 40, 67.6 + DZ, 0.75)
		krysz(if x > 0 then 2 else 1, x * (36.4 + DX), 49.6 + DZ, 0.8, x)
		daj("zaspa", x * (33 + DX), 67 + DZ, { kat = x * 0.3 })
		daj("zaspa", x * 52, 67.8 + DZ, { sk = 1.2, kat = -x * 0.2 })
		daj("zaspa", x * (31.4 + DX), -47.5, { sk = 0.7, kat = 1.4 })
		daj("zaspa", x * (45 + 0.5 * DX), T(14 * x), { sk = 0.9, kat = 1 + x })
		for i = 0, 9 do -- między płotem a trybuną
			local z = T(-25 + i * 8) + 2 * los(i, x, 3)
			if i % 3 == 1 then daj(if i % 2 == 0 then "krysz1" else "krysz2", x * (28.95 + DX), z, { sk = 0.24, kat = i, male = true }) else daj("zaspa", x * (28.95 + DX), z, { sk = 0.26, kat = pi / 2 + 0.2 * (i % 3), male = true }) end
		end
	end
	-- stawy: z prawej bałwan kot łowi ryby, z lewej sanki i drugi bałwan
	daj("wedka", STAW.x + 1.4, STAW.z, { sk = 1.15, kat = 0.5 })
	daj("balwan", STAW.x - 3.6, STAW.z + 1.6, { kat = -pi / 2 - 0.5, cien = 2.6, wys = { 2.6, 5, 2.2, 8.6 } })
	daj("sanki", -STAW.x - 3, STAW.z + 1, { sk = 1.2, kat = pi - 0.8, cien = 2.6 })
	daj("balwan", -STAW.x + 5, STAW.z - 1.4, { sk = 1.05, kat = pi - 0.5, cien = 2.6, wys = { 2.6, 5, 2.2, 8.6 } })
	krysz(2, STAW.x + 11.5, STAW.z - 3, 0.95, 2)
	krysz(1, -STAW.x - 11.5, STAW.z + 2, 0.95, 1)

	-- za ścianami: klify przodem do boiska, dalej szczyty
	for i, q in { { 92, -40, 2.1 }, { 98, 2, 2.5 }, { 95, 46, 2.2 }, { 91, 84, 1.9 } } do
		for _, x in { -1, 1 } do k.daj("klif", CF(x * q[1], -5, q[2] + 3 * x) * KAT(0, x * (pi / 2 + 0.3), 0), V3(1, 0.9 + 0.1 * ((i + (if x > 0 then 1 else 0)) % 2), 1) * q[3]) end
	end
	for i, q in { { -150, -96, 3.6 }, { 158, -70, 4 }, { -170, 30, 4 }, { 168, 60, 3.4 } } do k.daj("szczyt", CF(q[1], -19, q[2]) * KAT(0, i * pi / 2, 0), q[3]) end

	-- niebo: zorza powoli faluje, a gdy gracz przejdzie na NEON CITY, zachodzi za horyzont; z dalszych pasów jej nie widać
	Swiat.drobne(k.daj("gwiazdy", CF()).cz, zl + 62, 75)
	local wschod, byl = 1, nil -- 1: zorza na niebie, 0: pod horyzontem
	for i = 1, #ZORZE do
		local z = k.daj("zorza" .. i, CF())
		Swiat.drobne(z.cz, zl + 62, 75)
		c.rusza(z, function(t)
			if i == 1 then
				local dt = math.clamp(t - (byl or t), 0, 0.1)
				byl = t
				wschod = if Swiat.p.Z - zl < c.LD.DO - 8 then max(0, wschod - 0.5 * dt) else min(1, wschod + 0.5 * dt)
			end
			local u = 1 - wschod
			return CF(0, 9 * sin(t * 0.16 + i * 2) - 420 * u * u, 0) * KAT(0, 0.05 * sin(t * 0.09 + i * 2.1), 0)
		end)
	end
	for i, x in { -1, 1 } do
		local z = k.daj("platki", CF(x * 54, 0, 17))
		Swiat.drobne(z.cz, zl + 17)
		c.rusza(z, function(t) return CF(x * 54 + 1.2 * sin(t * 0.5 + i), -((t * 2.4 + 9 * i) % SPADA), 17) end)
	end
	local barwy = c.s.barwy -- światła i gwiazdy nie gasną w nastroju „noc”
	for i = #barwy, 1, -1 do if barwy[i].p.Material == Enum.Material.Neon then table.remove(barwy, i) end end
end
return st
