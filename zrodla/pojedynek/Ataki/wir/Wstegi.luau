--!native
-- Wstęgi wiatru: pula pierścieni z kostek (DaneWiatru.luau: modele/skille/wir.py). Pierścień ma promień 1 i oś +Y; tu dostaje miejsce NA BOISKU, promień i obrót.
-- Każda klatka: w:zacznij(), w:daj(kosc, cf, R, wys) tyle razy, ile trzeba, w:skoncz() chowa resztę. wys: grubość w górę względem promienia (1 = jak w danych).
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneWiatru)
local V3 = Vector3.new
local W = {}
W.__index = W
function W.nowe(dom, ile) -- ile: { kosc = liczba sztuk }
	local s = setmetatable({ p = {}, nr = {}, brak = {} }, W)
	for kosc, n in ile do
		local wzor = Mix.czesc(Dane, kosc)
		local t = {}
		for i = 1, n do
			local m = wzor:Clone()
			m.Name, m.Transparency, m.Parent = "Wiatr" .. kosc, 1, dom
			t[i] = { m = m, b = m.Size, wl = false }
		end
		s.p[kosc], s.nr[kosc] = t, 0
	end
	return s
end
function W:zacznij() for k in self.nr do self.nr[k] = 0 end end
function W:daj(kosc, cf, R, wys)
	if R < 0.06 then return end
	local n = self.nr[kosc] + 1
	local k = self.p[kosc][n]
	if not k then self.brak[kosc] = true return end
	self.nr[kosc] = n
	if not k.wl then
		k.wl = true
		k.m.Transparency = 0
	end
	k.m.Size = k.b * V3(R, R * (wys or 1), R)
	L.stan(k.m, cf)
end
function W:skoncz()
	for kosc, t in self.p do
		for i = self.nr[kosc] + 1, #t do
			if t[i].wl then
				t[i].wl = false
				t[i].m.Transparency = 1
			end
		end
	end
end
function W:schowaj()
	self:zacznij()
	self:skoncz()
end
return W
