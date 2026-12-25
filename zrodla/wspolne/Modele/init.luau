--!optimize 2
-- Siatki z tabel, które zapisuje modele/woksele.py: kształt buduje się raz, potem jest kopiowany, więc drugi taki sam model nic nie kosztuje.
-- Modele są z małych kostek (modele/woksele.py): ostre ścianki i spoiny cegiełek (Cegielki.luau). krok: bok kostki, z niego liczą się spoiny.
-- gladkie: numery barw, które leżą bez spoin (kartki notatnika).
-- dane = { barwy = { "RRGGBB", … }, kosci = { { nazwa, rodzic, x, y, z }, … }?, siatki = { { kosc =, v = { x,y,z w tysięcznych … cztery rogi na ściankę }, q = { barwa każdej ścianki … }, neon = bool? }, … } }
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local Cegielki = require(Wspolne:WaitForChild("Cegielki"))
local M = {}
local wzory = {} -- [dane] = { { m = MeshPart, kosc, neon }, … }

local function zKostek(dane, d, od) -- od: staw kości, żeby spoiny szły przez cały model jednym rytmem
	local v, n, c, uv, tr = {}, {}, {}, {}, {}
	local barwy = {}
	for i, b in dane.barwy do barwy[i] = Color3.fromHex(b) end
	local function punkt(i) return Vector3.new(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000 end
	local t = Cegielki.trojkaty(d)
	for i = 1, #t, 4 do
		local p = { punkt(t[i]), punkt(t[i + 1]), punkt(t[i + 2]) }
		local N = (p[2] - p[1]):Cross(p[3] - p[1]).Unit
		local ile, gladka = #v, dane.gladkie and table.find(dane.gladkie, t[i + 3])
		for q = 1, 3 do
			v[ile + q], n[ile + q], c[ile + q], uv[ile + q] = p[q], N, barwy[t[i + 3]], if gladka then Cegielki.GLADKO else Cegielki.uv(p[q] + od, N, dane.krok)
		end
		table.insert(tr, { ile + 1, ile + 2, ile + 3 })
	end
	return Cegielki.siatka(v, n, c, tr, uv, { neon = d.neon })
end
local function zbuduj(dane)
	local w, staw = {}, {}
	for _, k in dane.kosci or {} do staw[k[1]] = Vector3.new(k[3], k[4], k[5]) end
	for _, d in dane.siatki do
		local m = zKostek(dane, d, staw[d.kosc] or Vector3.zero)
		if d.neon then m.Color = Color3.fromRGB(205, 205, 210) end
		m.Name = d.kosc or "Czesc"
		table.insert(w, { m = m, kosc = d.kosc, neon = d.neon })
	end
	return w
end
local function wzor(dane)
	local w = wzory[dane]
	while w == "budowa" do
		task.wait()
		w = wzory[dane]
	end
	if w then return w end
	wzory[dane] = "budowa"
	local ok, x = pcall(zbuduj, dane)
	wzory[dane] = if ok then x else nil -- po błędzie następny spróbuje jeszcze raz, zamiast czekać bez końca
	if not ok then error(x, 0) end
	return x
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
