--!native
--!optimize 2
-- SZKŁO: lustra Mirror Maze i ich odbicia jako płytki z pikseli (DaneLuster.luau, rysuje je modele/skille/lustro.py). Jedna siatka na rodzaj i kopie w puli.
-- Lustro składa się z warstw w jednym układzie: rama, szyba, blask, odbicie (kot, smutny, pilka), rysy. „Odbicie” to płaska sylwetka, a nie drugi kotek.
--   s:zacznij() … s:daj("rama", cf, skala) … s:skoncz()    układ: +X szerokość (1), +Y wysokość, przodem do +Z; punkty już na boisku (L.naBoisku)
local L = require(script.Parent.Klocki)
local Dane = require(script.Parent.DaneLuster)
local V3 = Vector3.new
local T = {}
T.__index = T
T.PROP = #Dane.rama / #Dane.rama[1] -- wysokość lustra do szerokości
T.KROTKI = #Dane.kot / #Dane.kot[1] -- to samo dla odbicia kotka
T.SZYBA = { 16 / 24, 30 / 24, -4 / 24 } -- szyba: szerokość, wysokość i środek (w szerokościach lustra)

local barwy = {}
for z, h in Dane.paleta do barwy[z] = Color3.fromHex(h) end
-- warstwy: { obrazek, z tyłu, z przodu, obrazek tyłu albo nil }; szerokość całości = 1, środek w zerze. Sąsiednie piksele tej samej barwy łączą się w prostokąty.
local function plytka(warstwy, swieci) -- swieci: Neon, barwy przeliczone na te z ekranu
	local em = L.siatka()
	local nx, ny = #warstwy[1][1][1], #warstwy[1][1]
	local kr = 1 / nx
	L.naroza(em, ny * kr / 2 + 0.02)
	local kol = {}
	local function kolor(z, m)
		local id = z .. m
		if not kol[id] then
			local c = if swieci then L.E(barwy[z]) else barwy[z]
			kol[id] = em:AddColor(Color3.new(c.R * m, c.G * m, c.B * m), 1)
		end
		return kol[id]
	end
	local function sciana(a, b, c, d, k, ku)
		if (b - a):Cross(c - a):Dot(ku) < 0 then b, d = d, b end
		local n = em:AddNormal(ku)
		local va, vb, vc, vd = em:AddVertex(a), em:AddVertex(b), em:AddVertex(c), em:AddVertex(d)
		for _, f in { em:AddTriangle(va, vb, vc), em:AddTriangle(va, vc, vd) } do
			em:SetFaceColors(f, { k, k, k })
			em:SetFaceNormals(f, { n, n, n })
		end
	end
	local function X(i) return (i - 1) * kr - 0.5 end
	local function Y(j) return (ny / 2 - j + 1) * kr end
	for _, w in warstwy do
		local z0, z1 = w[2], w[3]
		local function pole(ob, i, j)
			local r = ob[j]
			local z = r and r:sub(i, i) or "."
			return if z == "" then "." else z
		end
		local function lico(ob, z, ku, odbij)
			local zajete = {}
			for j = 1, ny do
				for i = 1, nx do
					local c = pole(ob, i, j)
					if c ~= "." and not zajete[i + j * 100] then
						local i1, j1 = i, j
						while pole(ob, i1 + 1, j) == c and not zajete[i1 + 1 + j * 100] do i1 += 1 end
						while j1 < ny do
							local ok = true
							for a = i, i1 do if pole(ob, a, j1 + 1) ~= c or zajete[a + (j1 + 1) * 100] then ok = false break end end
							if not ok then break end
							j1 += 1
						end
						for a = i, i1 do for b = j, j1 do zajete[a + b * 100] = true end end
						local x0, x1 = X(i) * odbij, X(i1 + 1) * odbij
						sciana(V3(x0, Y(j), z), V3(x1, Y(j), z), V3(x1, Y(j1 + 1), z), V3(x0, Y(j1 + 1), z), kolor(c, 1), V3(0, 0, ku))
					end
				end
			end
		end
		lico(w[1], z1, 1, 1)
		if w[4] then lico(w[4], z0, -1, -1) end
		if not w[4] then continue end -- płaska naklejka na szybie: bez pleców i bez brzegu
		for _, s in { { 1, 0, 0.80 }, { -1, 0, 0.88 }, { 0, -1, 1 }, { 0, 1, 0.62 } } do -- brzeg: pasek tam, gdzie obok jest pusto (ostatnia liczba: jasność boku)
			local pion = s[1] ~= 0
			for u = 1, if pion then nx else ny do
				local v, vn = 1, if pion then ny else nx
				while v <= vn do
					local function kto(q) -- barwa brzegu w polu q albo nil
						local i, j = if pion then u else q, if pion then q else u
						local c = pole(w[1], i, j)
						return if c ~= "." and pole(w[1], i + s[1], j + s[2]) == "." then c else nil
					end
					local c = kto(v)
					if not c then
						v += 1
					else
						local e = v
						while e < vn and kto(e + 1) == c do e += 1 end
						if pion then
							local x = X(if s[1] > 0 then u + 1 else u)
							sciana(V3(x, Y(v), z0), V3(x, Y(e + 1), z0), V3(x, Y(e + 1), z1), V3(x, Y(v), z1), kolor(c, s[3]), V3(s[1], 0, 0))
						else
							local y = Y(if s[2] > 0 then u + 1 else u)
							sciana(V3(X(v), y, z0), V3(X(e + 1), y, z0), V3(X(e + 1), y, z1), V3(X(v), y, z1), kolor(c, s[3]), V3(0, -s[2], 0))
						end
						v = e + 1
					end
				end
			end
		end
	end
	return L.czesc(em, if swieci then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
end

-- rodzaj, sztuk, warstwy, świeci
local RODZAJE = {
	{ "rama", 10, { { Dane.rama, -0.045, 0.045, Dane.ramaTyl } } },
	{ "szyba", 10, { { Dane.szyba, -0.030, 0.000, Dane.szybaTyl } } },
	{ "blask", 10, { { Dane.blask, 0.022, 0.030 } }, true },
	{ "kot", 9, { { Dane.kot, 0.004, 0.030 } } },
	{ "smutny", 8, { { Dane.smutny, 0.004, 0.030 } } },
	{ "pilka", 8, { { Dane.pilka, 0.01, 0.034 } } },
	{ "rysy", 8, { { Dane.rysy, 0.012, 0.034 } }, true },
	{ "odl1", 16, { { Dane.odl1, -0.14, 0.14, Dane.odl1 } }, true },
	{ "odl2", 16, { { Dane.odl2, -0.14, 0.14, Dane.odl2 } }, true },
	{ "odl3", 16, { { Dane.odl3, -0.14, 0.14, Dane.odl3 } }, true },
	{ "krag", 2, { { Dane.krag, 0, 0.004 } }, true },
}
function T.nowy(dom, bez) -- bez: zbiór rodzajów, których ten wynik nie potrzebuje
	local s = setmetatable({ pule = {} }, T)
	for _, w in RODZAJE do
		if bez[w[1]] then continue end
		local wzor = plytka(w[3], w[4])
		local p = { cz = {}, nr = 0, bylo = 0 }
		for i = 1, w[2] do
			local m = if i == 1 then wzor else wzor:Clone()
			m.Name, m.Transparency, m.Parent = "Szklo" .. w[1], 1, dom
			p.cz[i] = { m = m, b = m.Size, wl = false, sk = 0 }
		end
		s.pule[w[1]] = p
	end
	return s
end
function T:zacznij() for _, p in self.pule do p.nr = 0 end end
function T:daj(nazwa, cf, skala)
	if skala < 0.04 then return end
	local p = self.pule[nazwa]
	local x = p.cz[p.nr + 1]
	if not x then
		if not p.brak then
			p.brak = true
			warn("Szklo: zabrakło  " .. nazwa)
		end
		return
	end
	p.nr += 1
	skala = math.round(skala * 50) / 50
	if x.sk ~= skala then
		x.sk = skala
		x.m.Size = x.b * skala
	end
	if not x.wl then
		x.wl = true
		x.m.Transparency = 0
	end
	L.stan(x.m, cf)
end
function T:skoncz()
	for _, p in self.pule do
		for i = p.nr + 1, p.bylo do
			p.cz[i].wl = false
			p.cz[i].m.Transparency = 1
		end
		p.bylo = p.nr
	end
end
function T:schowaj()
	self:zacznij()
	self:skoncz()
end
return T
