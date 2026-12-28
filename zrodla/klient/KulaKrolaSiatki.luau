--!native
--!optimize 2
-- Kształty sceny ROYAL ORB (KulaKrola.luau): czyta zapis kostek z KulaKrolaDane.luau, składa kopułę nieba i gwiazdy, rozwija ruch z Blendera.
--   S.wzor(nazwa) → MeshPart-wzorzec (za pierwszym razem buduje siatkę i oddaje klatki);  S.kopia(nazwa, dom)  z gotowego wzorca, bez czekania
--   S.odlamek(obręcz, segment, t) → CFrame względem środka kuli;  S.kat("PLATKI" | "LISCIE", płatek, t) → stopnie
-- Każda siatka powstaje przez L.siatka(), po jednej naraz, i od razu przechodzi na zwykłą zawartość, więc nie zajmuje miejsca w limicie ośmiu edytowalnych.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local D = require(script.Parent:WaitForChild("KulaKrolaDane"))
local V3, C3, CF = Vector3.new, Color3.new, CFrame.new
local byte, max, min, floor, abs, pi, sin, cos = string.byte, math.max, math.min, math.floor, math.abs, math.pi, math.sin, math.cos
local ATR = Enum.MeshAttribute
local S = {}

local function cyfra(c) return if c == 125 then 58 else c - 35 end
local OSIE = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
local NORMALNE = { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis }
local odpoczynek = 0 -- kiedy ostatnio oddana klatka
local function oddech() -- budowa w tle: najwyżej ok. 3 ms na klatkę
	if os.clock() - odpoczynek > 0.003 then
		task.wait()
		odpoczynek = os.clock()
	end
end

-- punkty, trójki numerów punktów i barwa każdej trójki → część; normalne i barwy są wspólne dla całej siatki, więc zajmują mało pamięci
local function zloz(v, uv, trojki, normalna, barwa, normalne, barwy, o)
	local em = L.siatka()
	local r = 0
	for _, p in v do r = max(r, abs(p.X), abs(p.Y), abs(p.Z)) end
	L.naroza(em, r + 0.01)
	local function numery(lista, id)
		local w = table.create(#lista)
		for i, x in lista do w[i] = { id[x[1]], id[x[2]], id[x[3]] } end
		return w
	end
	local function rowne(id, ktory) -- cała trójka ma tę samą normalną albo barwę: jedna tabelka na każdą
		local t, w = {}, table.create(#ktory)
		for i, x in id do t[i] = { x, x, x } end
		for i, x in ktory do w[i] = t[x] end
		return w
	end
	local fi = em:BatchAdd(ATR.Face, numery(trojki, em:BatchAdd(ATR.Vertex, v)))
	em:BatchSetFaceAttributes(fi, rowne(em:BatchAdd(ATR.Normal, normalne), normalna))
	em:BatchSetFaceAttributes(fi, rowne(em:BatchAdd(ATR.Color, barwy, table.create(#barwy, 1)), barwa))
	if uv then em:BatchSetFaceAttributes(fi, numery(trojki, em:BatchAdd(ATR.UV, uv))) end
	local m = L.czesc(em, if o.neon then Enum.Material.Neon elseif uv then Enum.Material.Plaster else Enum.Material.SmoothPlastic, 0)
	if uv then m.TextureID = Cegielki.OBRAZ end
	return m
end

local function kostki(d) -- jeden kształt z KulaKrolaDane
	local barwy = {}
	for i = 1, #d.barwy, 6 do
		local c = Color3.fromHex(string.sub(d.barwy, i, i + 5))
		table.insert(barwy, if d.neon and not d.bez then L.E(c) else c)
	end
	local n = #d.q // 7
	local v, uv = table.create(4 * n), if d.neon or d.bez then nil else table.create(4 * n)
	local trojki, normalna, barwa = table.create(2 * n), table.create(2 * n), table.create(2 * n)
	local staw = d.staw or Vector3.zero
	for i = 0, n - 1 do
		if i % 160 == 159 then oddech() end
		local c, k, x, y, z, a, b = byte(d.q, 7 * i + 1, 7 * i + 7)
		k = cyfra(k)
		local os = k // 2
		local p = V3(cyfra(x), cyfra(y), cyfra(z))
		if k % 2 == 0 then p += OSIE[os + 1] end
		p = (p + d.lo) * d.krok - staw
		local da, db = OSIE[(os + 1) % 3 + 1] * ((cyfra(a) + 1) * d.krok), OSIE[(os + 2) % 3 + 1] * ((cyfra(b) + 1) * d.krok)
		if k % 2 == 1 then da, db = db, da end
		local j, nor = 4 * i, NORMALNE[k + 1]
		v[j + 1], v[j + 2], v[j + 3], v[j + 4] = p, p + da, p + da + db, p + db
		if uv then for q = 1, 4 do uv[j + q] = Cegielki.uv(v[j + q], nor, d.krok) end end
		trojki[2 * i + 1], trojki[2 * i + 2] = { j + 1, j + 2, j + 3 }, { j + 1, j + 3, j + 4 }
		normalna[2 * i + 1], normalna[2 * i + 2] = k + 1, k + 1
		barwa[2 * i + 1], barwa[2 * i + 2] = cyfra(c) + 1, cyfra(c) + 1
	end
	return zloz(v, uv, trojki, normalna, barwa, NORMALNE, barwy, d)
end

---------------------------------------------------------------- niebo: kopuła w równych pasach i gwiazdy-krzyżyki, każde w jednej siatce
local function niebo()
	local P, n = D.UKLAD.NIEBO, 36
	local v, trojki, normalna, barwa, barwy = {}, {}, {}, {}, {}
	for i, p in P do
		if p[3] then table.insert(barwy, L.E(p[3])) end
		for j = 0, n do
			local a = 2 * pi * j / n
			table.insert(v, V3(p[2] * sin(a), p[1], p[2] * cos(a)))
		end
		if i == 1 then continue end
		for j = 1, n do
			local a, b = (i - 2) * (n + 1) + j, (i - 1) * (n + 1) + j
			for _, q in { { a, a + 1, b + 1 }, { a, b + 1, b } } do
				table.insert(trojki, { q[1], q[3], q[2] }) -- widać od środka
				table.insert(normalna, 1)
				table.insert(barwa, i - 1)
			end
		end
	end
	return zloz(v, nil, trojki, normalna, barwa, NORMALNE, barwy, { neon = true })
end
local BARWY_G = { Color3.fromHex("FFF4D8"), Color3.fromHex("D8D0FF"), Color3.fromHex("FFD8F0"), Color3.fromHex("BCE8FF") }
local function gwiazdy()
	local v, trojki, normalna, barwa, barwy = {}, {}, {}, {}, {}
	for i, c in BARWY_G do barwy[i] = L.E(c) end
	for i = 1, 120 do
		local f = pi + (L.los(i, 1) - 0.5) * 3.4 -- przed widzem, który patrzy w −Z
		local y = -4 + 104 * L.los(i, 2) ^ 1.3
		local r = if y < 60 then 140 else 128 - (y - 60) * 0.7
		local s = CFrame.lookAt(V3(r * sin(f), y, r * cos(f)), V3(0, 6, 0)) -- przodem do sali
		local b = 0.34 + 0.34 * L.los(i, 3)
		local duza = i % 5 == 0
		for _, q in if duza then { { 3, 1 }, { 1, 3 } } else { { 1, 1 } } do
			local j, w, h = #v, q[1] * b / 2, q[2] * b / 2
			local z = -0.02 * q[1]
			for _, e in { { -w, -h }, { w, -h }, { w, h }, { -w, h } } do table.insert(v, s * V3(e[1], e[2], z)) end
			for _, e in { { j + 1, j + 3, j + 2 }, { j + 1, j + 4, j + 3 } } do
				table.insert(trojki, e)
				table.insert(normalna, 1)
				table.insert(barwa, i % 4 + 1)
			end
		end
	end
	return zloz(v, nil, trojki, normalna, barwa, NORMALNE, barwy, { neon = true })
end
local WLASNE = { niebo = niebo, gwiazdy = gwiazdy }

---------------------------------------------------------------- wzorce i kopie
local wzory = {}
function S.wzor(nazwa) -- jak L.wzor: równoczesne pytania czekają na jedną budowę, a po błędzie następne próbuje od nowa
	while wzory[nazwa] == "budowa" do task.wait() end
	if not wzory[nazwa] then
		wzory[nazwa] = "budowa"
		local ok, m = pcall(function() return if WLASNE[nazwa] then WLASNE[nazwa]() else kostki(D.MODELE[nazwa] or error("brak kształtu " .. nazwa)) end)
		wzory[nazwa] = if ok then m else nil
		if not ok then error(m, 0) end
		m.Name = nazwa
	end
	return wzory[nazwa]
end
function S.jest(nazwa) return typeof(wzory[nazwa]) == "Instance" end
function S.kopia(nazwa, dom)
	local m = wzory[nazwa]:Clone()
	m.Parent = dom
	return m
end
S.NAZWY = { "niebo", "gwiazdy" }
for n in D.MODELE do table.insert(S.NAZWY, n) end
table.sort(S.NAZWY)

---------------------------------------------------------------- ruch z Blendera
local R = D.RUCH
local odlamki, katy = {}, {}
function S.rozwin() -- raz, w tle
	if odlamki[3] then return end
	for h, seg in R.ODLAMKI do
		local w = {}
		for i, s in seg do
			local t = table.create(#s // 10)
			for j = 1, #s, 10 do
				local a, b, c, d, e, f, p, q, r, u = byte(s, j, j + 9)
				local function m(x, y) return ((cyfra(x) * 90 + cyfra(y)) / 8099 * 2 - 1) * R.ZAKRES end
				local x, y, z, o = cyfra(p) / 44.5 - 1, cyfra(q) / 44.5 - 1, cyfra(r) / 44.5 - 1, cyfra(u) / 44.5 - 1
				local n = math.sqrt(x * x + y * y + z * z + o * o)
				x, y, z, o = x / n, y / n, z / n, o / n
				table.insert(t, CF(m(a, b), m(c, d), m(e, f),
					1 - 2 * (y * y + z * z), 2 * (x * y - z * o), 2 * (x * z + y * o),
					2 * (x * y + z * o), 1 - 2 * (x * x + z * z), 2 * (y * z - x * o),
					2 * (x * z - y * o), 2 * (y * z + x * o), 1 - 2 * (x * x + y * y)))
			end
			w[i] = t
		end
		oddech()
		odlamki[h] = w
	end
	for _, n in { "PLATKI", "LISCIE" } do
		local t = {}
		for j = 1, #R[n], 2 do
			local a, b = byte(R[n], j, j + 1)
			table.insert(t, (cyfra(a) * 90 + cyfra(b)) / 8099 * 140 - 20)
		end
		katy[n] = t
	end
end
S.ODLAMEK_S = 0 -- ile sekund ma zapis odłamków
function S.odlamek(h, i, t)
	local w = odlamki[h][i]
	S.ODLAMEK_S = (#w - 1) * R.KROK
	local x = min(max(0, t / R.KROK), #w - 1.001)
	local a = floor(x)
	return w[a + 1]:Lerp(w[a + 2], x - a)
end
function S.kat(n, i, t)
	local w = katy[n]
	local x = min(max(0, t / R.KROK), #w / 6 - 1.001)
	local a = floor(x)
	local p, q = w[a * 6 + i], w[a * 6 + 6 + i]
	return p + (q - p) * (x - a)
end
local RAD = math.rad
function S.obrecz(h, i, t) -- segment obręczy przed pęknięciem; t: sekundy od pęknięcia (ujemne); promień 1
	local p = R.PRZECHYLY[h]
	return CFrame.Angles(RAD(p[1]), RAD(p[2]), RAD(p[3])) * CFrame.Angles(0, RAD(R.KAT0[h] + R.OBROT[h] * t + 45 * (i - 1)), 0)
end
return S
