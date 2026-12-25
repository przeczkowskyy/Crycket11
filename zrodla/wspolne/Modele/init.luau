--!optimize 2
-- Siatki z tabel (format DaneKota.luau): kształt buduje się raz, potem jest kopiowany, więc drugi taki sam model nic nie kosztuje.
-- Modele z małych kostek (modele/woksele.py) mają w danych pole krok: dostają wtedy ostre ścianki i spoiny cegiełek (Cegielki.luau).
-- dane = { barwy = { "RRGGBB", … }, kosci = { { nazwa, rodzic, x, y, z }, … }?, siatki = { { kosc =, v = { x,y,z w tysięcznych … }, t = { a,b,c,barwa … }, neon = bool? }, … } }
local AssetService = game:GetService("AssetService")
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local M = {}
local wzory = {} -- [dane] = { { m = MeshPart, kosc, neon }, … }

local function zKostek(dane, d, od) -- od: staw kości, żeby spoiny szły przez cały model jednym rytmem
	local v, n, c, uv, tr = {}, {}, {}, {}, {}
	local barwy = {}
	for i, b in dane.barwy do barwy[i] = Color3.fromHex(b) end
	local function punkt(i) return Vector3.new(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000 end
	for i = 1, #d.t, 4 do
		local p = { punkt(d.t[i]), punkt(d.t[i + 1]), punkt(d.t[i + 2]) }
		local N = (p[2] - p[1]):Cross(p[3] - p[1]).Unit
		local ile = #v
		for q = 1, 3 do
			v[ile + q], n[ile + q], c[ile + q], uv[ile + q] = p[q], N, barwy[d.t[i + 3]], Cegielki.uv(p[q] + od, N, dane.krok)
		end
		table.insert(tr, { ile + 1, ile + 2, ile + 3 })
	end
	return Cegielki.siatka(v, n, c, tr, uv, { neon = d.neon })
end
local function wzor(dane)
	local w = wzory[dane]
	while w == "budowa" do
		task.wait()
		w = wzory[dane]
	end
	if w then return w end
	wzory[dane] = "budowa"
	w = {}
	local staw = {}
	for _, k in dane.kosci or {} do staw[k[1]] = Vector3.new(k[3], k[4], k[5]) end
	for _, d in dane.siatki do
		if dane.krok then
			local m = zKostek(dane, d, staw[d.kosc] or Vector3.zero)
			if d.neon then m.Color = Color3.fromRGB(205, 205, 210) end
			m.Name = d.kosc or "Czesc"
			table.insert(w, { m = m, kosc = d.kosc, neon = d.neon })
			continue
		end
		local em = L.siatka()
		local r = 0
		for _, x in d.v do r = math.max(r, math.abs(x) / 1000) end
		L.naroza(em, r + 0.02)
		local kol = {}
		for i, b in dane.barwy do kol[i] = em:AddColor(Color3.fromHex(b), 1) end
		local ids = {} -- każdy wierzchołek raz: sąsiednie trójkąty cieniują się gładko, a ostre kanty mają w danych osobne wierzchołki
		local function wierz(i)
			local id = ids[i]
			if not id then
				id = em:AddVertex(Vector3.new(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000)
				ids[i] = id
			end
			return id
		end
		for i = 1, #d.t, 4 do
			local c = kol[d.t[i + 3]]
			em:SetFaceColors(em:AddTriangle(wierz(d.t[i]), wierz(d.t[i + 1]), wierz(d.t[i + 2])), { c, c, c })
		end
		local m = L.czesc(em, if d.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
		if d.neon then m.Color = Color3.fromRGB(205, 205, 210) end
		m.Name = d.kosc or "Czesc"
		table.insert(w, { m = m, kosc = d.kosc, neon = d.neon })
	end
	wzory[dane] = w
	return w
end

function M.przygotuj(dane) wzor(dane) end -- buduje kształt z wyprzedzeniem (oddaje klatki, gdy ktoś już go buduje)
function M.nowy(dane, skala)
	local s = skala or 1
	local dom = Instance.new("Folder")
	dom.Name = "Model"
	local o = { dom = dom, cz = {}, st = {}, k = s }
	for _, d in dane.kosci or {} do o.st[d[1]] = Vector3.new(d[3], d[4], d[5]) end
	for i, w in wzor(dane) do
		local m = w.m:Clone()
		m.Size *= s
		m.Parent = dom
		o.cz[i] = { m = m, kosc = w.kosc, neon = w.neon }
	end
	return o
end
return M
