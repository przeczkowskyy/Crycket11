--!native
--!optimize 2
-- Kot-wieloryb (DaneWieloryba.luau: modele/skille/otchlan.py) płynie po krzywej: każdy odcinek kręgosłupa stoi na niej osobno, więc całe ciało wygina się w łuk.
--   w:ustaw(tor, s0, skala, o)  tor(s) → punkt NA BOISKU po s studach drogi; s0: gdzie jest czubek nosa. Reszta ciała jest za nim (s0 − odległość).
--   o: { bok = kierunek poziomy: prawy bok wieloryba, pysk = otwarcie w stopniach, pletwy = kąt machania, uszy = położenie do tyłu, oko = otwarcie 0–1,
--        zrenica = 0 szparka … 1 okrągła, zgniot = 0–1 spłaszczony nos, glowa = dodatkowy obrót głowy }
--   w.glowa, w.tulow, w.ogon: układy kości na boisku (przód −Z), w.skala
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneWieloryba)
local DaneO = require(script.Parent.DaneOka)
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local rad, max, min, sin = math.rad, math.max, math.min, math.sin
local W = {}
W.__index = W
local K = 0.25 -- bok kostki modelu
W.K = K
local NOS = -23 -- czubek nosa, w kostkach
-- odcinki kręgosłupa: od, do (kostki), jak w modele/skille/otchlan.py
local KREGI = { { "Glowa", -22, -6 }, { "Tulow", -6, 8 }, { "Ogon1", 8, 18 }, { "Ogon2", 18, 28 }, { "Pletwa", 28, 36 } }
W.DLUGOSC = (38 - NOS) * K -- od nosa do końca ogona przy skali 1
local OKO = V3(9.9, 3.6, -18.6) * K -- środek oka na prawym boku
local OBR_OKA = { KAT(0, rad(58), 0) * KAT(rad(6), 0, 0), KAT(0, rad(-58), 0) * KAT(rad(6), 0, 0) } -- lewe, prawe: trochę do przodu, widać je z boku i z przodu

function W.nowy(dom)
	local w = setmetatable({ rz = Mix.rzezba(dom, Dane), oczy = {}, wl = false }, W)
	for i = 1, 2 do
		local o = {}
		for _, n in { "Oko", "Zrenica" } do
			local m = Mix.czesc(DaneO, n):Clone()
			m.Name, m.Transparency, m.Parent = n, 1, dom
			o[n] = { m = m, b = m.Size }
		end
		w.oczy[i] = o
	end
	return w
end
function W:_widac(jest)
	if self.wl == jest then return end
	self.wl = jest
	self.rz:_widac(jest)
	for _, o in self.oczy do for _, x in o do x.m.Transparency = if jest then 0 else 1 end end
end
function W:schowaj() self:_widac(false) end

local function kosc(rz, n, cf, skala) -- cf już na boisku
	local x = rz.k[n]
	x.cf = cf
	if x.skala ~= skala then
		x.skala = skala
		x.m.Size = x.b * skala
	end
	L.stan(x.m, cf)
	return cf
end
function W:ustaw(tor, s0, skala, o)
	self:_widac(true)
	self.skala = skala
	local rz = self.rz
	local uk = {}
	local P = {}
	local function pkt(z) -- punkt kręgosłupa w kostce z
		if not P[z] then P[z] = tor(s0 - (z - NOS) * K * skala) end
		return P[z]
	end
	for _, d in KREGI do
		local a, b = pkt(d[2]), pkt(d[3])
		local dir = (a - b).Unit
		local pr = (o.bok - dir * o.bok:Dot(dir)).Unit
		uk[d[1]] = CFrame.fromMatrix((a + b) / 2, pr, pr:Cross(dir), -dir)
	end
	if o.glowa then -- obrót głowy wokół karku
		local kark = CF(0, 0, 8 * K * skala)
		uk.Glowa = uk.Glowa * kark * o.glowa * kark:Inverse()
	end
	for n, cf in uk do kosc(rz, n, cf, skala) end
	local function dziecko(n, rodzic, obr)
		local x = rz.k[n]
		return kosc(rz, n, uk[rodzic] * CF((x.staw - rz.k[rodzic].staw) * skala) * (obr or CFrame.identity), skala)
	end
	dziecko("Zuchwa", "Glowa", KAT(rad(-(o.pysk or 0)), 0, 0))
	dziecko("Znak", "Glowa")
	dziecko("Gwiazdy", "Tulow")
	local u, p = rad(o.uszy or 0), rad(o.pletwy or 0)
	dziecko("UchoL", "Glowa", KAT(u, 0, 0.35 * math.abs(u)))
	dziecko("UchoP", "Glowa", KAT(u, 0, -0.35 * math.abs(u)))
	local tyl = rad(o.zloz or 0) -- płetwy złożone wzdłuż ciała
	dziecko("PletwaL", "Tulow", KAT(0, tyl, 0) * KAT(0, 0, p + 0.25))
	dziecko("PletwaP", "Tulow", KAT(0, -tyl, 0) * KAT(0, 0, -p - 0.25))
	local bok = 2.0 * skala * (o.oczy or 1)
	for i, x in self.oczy do
		local z = if i == 1 then -1 else 1
		local cf = uk.Glowa * CF((V3(OKO.X * z, OKO.Y, OKO.Z) - rz.k.Glowa.staw) * skala) * OBR_OKA[i]
		local otw, zr = max(0.10, o.oko or 1), o.zrenica or 0.4
		x.Oko.m.Size = V3(x.Oko.b.X, x.Oko.b.Y * otw, x.Oko.b.Z * 1.6) * bok
		L.stan(x.Oko.m, cf)
		x.Zrenica.m.Size = V3(x.Zrenica.b.X * L.mix(0.42, 1.5, zr), x.Zrenica.b.Y * otw * L.mix(1, 1.08, zr), x.Zrenica.b.Z * 1.6) * bok
		L.stan(x.Zrenica.m, cf * CF(0, 0, -0.05 * bok))
	end
	self.glowa, self.tulow, self.ogon, self.pletwa = uk.Glowa, uk.Tulow, uk.Ogon2, uk.Pletwa
end
return W
