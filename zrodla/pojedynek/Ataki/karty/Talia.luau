--!native
--!optimize 2
-- TALIA: karty z pikseli (DaneKart.luau, rysuje je modele/skille/karty.py) jako prawdziwe płytki: z przodu znak, z tyłu łapki, dookoła kremowy brzeg.
-- Mała karta to jedna siatka i kopie w puli, ogromna karta ma wypukłego jokera. Wszystko już na boisku (woła się w L.naBoisku):
--   t:zacznij() … t:daj("ryba", cf, skala) … t:skoncz()    karta w układzie: +X szerokość (1), +Y długość (T.PROP), przodem do +Z
local L = require(script.Parent.Klocki)
local Dane = require(script.Parent.DaneKart)
local V3 = Vector3.new
local T = {}
T.__index = T
T.PROP = #Dane.lapka / #Dane.lapka[1]
T.DUZA = #Dane.duza / #Dane.duza[1] -- wysokość ogromnej karty do szerokości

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
		for _, s in { { 1, 0, 0.80 }, { -1, 0, 0.88 }, { 0, -1, 1 }, { 0, 1, 0.62 } } do -- brzeg: pasek tam, gdzie obok jest pusto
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

function T.nowy(dom, joker) -- joker: "wesoly" albo "smutny"
	local s = setmetatable({ pule = {} }, T)
	for _, w in { { "lapka", 15 }, { "ryba", 15 }, { "blazen", 9 } } do
		local wzor = plytka({ { Dane[w[1]], -0.035, 0.035, Dane.tyl } })
		local p = { cz = {}, nr = 0, bylo = 0 }
		for i = 1, w[2] do
			local m = if i == 1 then wzor else wzor:Clone()
			m.Name, m.Transparency, m.Parent = "Karta" .. w[1], 1, dom
			p.cz[i] = { m = m, b = m.Size, wl = false, sk = 0 }
		end
		s.pule[w[1]] = p
	end
	-- ogromna karta: zwykły karton, a świeci tylko wypukły joker (mniej niż jedna trzecia powierzchni), żeby w nocy było widać minę
	for _, w in { { "ogromna", plytka({ { Dane.duza, -0.02, 0.02, Dane.duzyTyl } }) }, { "joker", plytka({ { Dane[joker], 0.018, 0.052 } }, true) } } do
		w[2].Name, w[2].Transparency, w[2].Parent = "Karta" .. w[1], 1, dom
		s.pule[w[1]] = { cz = { { m = w[2], b = w[2].Size, wl = false, sk = 0 } }, nr = 0, bylo = 0 }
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
			warn("Talia: zabrakło kart " .. nazwa)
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
