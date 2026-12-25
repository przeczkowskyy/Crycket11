--!native
--!optimize 2
-- Cielsko smoka: człony z kostek jeden za drugim, grube przy karku, cienkie w ogonie (rzeźby z modele/smok.py: A ze złotym kolcem, B gładkie łączenie).
-- Wszystkie punkty są już na boisku, więc smok ma tę samą długość z każdego miejsca strzału i nigdzie się nie rozciąga.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneCielska)
local C = { ILE = 28, ODSTEP = 1.06 }
C.__index = C
local GRUBOSC = { { 0, 0.95 }, { 0.15, 1.15 }, { 0.36, 1.36 }, { 0.62, 1.05 }, { 0.84, 0.62 }, { 1, 0.26 } } -- połowa grubości w studach

function C.nowe(dom)
	local s = setmetatable({ cz = {} }, C)
	for i = 1, C.ILE do
		local w = L.klucze(GRUBOSC, (i - 1) / (C.ILE - 1), 2)
		local h = math.clamp(math.round(w / Dane.krok), 1, 4)
		local a = i % 2 == 1
		local m = Mix.czesc(Dane, "C" .. h .. (if a then "A" else "B")):Clone()
		m.Name, m.Transparency, m.Parent = "Cielsko" .. i, 1, dom
		s.cz[i] = { m = m, b = m.Size, sk = w / (h * Dane.krok) * (if a then 1 else 0.90), wl = false } -- łączenie jest węższe, więc ścianki się nie pokrywają
	end
	return s
end
-- P[0..ILE+1]: punkty od karku do ogona, gora[i]: kierunek grzbietu, grub[i]: 0–1 (0 chowa człon)
function C:ustaw(P, gora, grub)
	for i, x in self.cz do
		local g = if P then grub[i] else 0
		local jest = g > 0.06
		if x.wl ~= jest then
			x.wl = jest
			x.m.Transparency = if jest then 0 else 1
		end
		if jest then
			local d = P[i - 1] - P[i + 1]
			if d.Magnitude < 1e-3 then d = Vector3.zAxis end
			x.m.Size = x.b * (x.sk * g)
			L.stan(x.m, CFrame.lookAlong(P[i], d, gora[i]))
		end
	end
end
return C
