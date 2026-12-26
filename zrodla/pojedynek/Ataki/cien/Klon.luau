--!native
--!optimize 2
-- Cień-klon kotka (DaneCienia.luau: modele/skille/cien.py): ciemne ciało, świecący obrys, oczy, które się zapalają, i szal na wietrze.
--   k:ustaw(cf, skala, poza, o)  cf: miejsce między stopami, przodem −Z, NA BOISKU; poza: tabela kątów w stopniach (Klon.POZY, Klon.miedzy)
--   o: { oko = otwarcie oczu 0–1, t = czas (szal), wiatr = 0 wisi … 1 leży na wietrze }
--   Klon.kopie(cel, kier, gora, skala, poza)  → cf, przy którym podeszwa prawej nogi dotyka punktu `cel`, a ciało celuje w `kier`
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneCienia)
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, max, abs = math.rad, math.sin, math.max, math.abs
local K = {}
K.__index = K
local ST = {}
for _, k in Dane.kosci do ST[k[1]] = V3(k[3], k[4], k[5]) end
K.WYS = 23 * Dane.krok -- wzrost z uszami przy skali 1
K.SIAD = 4.2 * Dane.krok -- wysokość siedzenia nad stopami
-- tp pochylenie w przód, ty skręt, tr przechył, gp głowa w górę, gy głowa w lewo; ręce lewa i prawa: do przodu, w bok; nogi lewa i prawa: do przodu, w bok
K.POZY = {
	STOI = { tp = 0, ty = 0, tr = 0, gp = 0, gy = 0, lp = 8, lb = 16, pp = 8, pb = 16, nl = 0, nlb = 4, np = 0, npb = 4 },
	WSTAJE = { tp = 12, ty = 0, tr = 0, gp = -10, gy = 0, lp = -30, lb = 60, pp = -30, pb = 60, nl = 0, nlb = 6, np = 0, npb = 6 },
	KRZYZ = { tp = 2, ty = 0, tr = 0, gp = -4, gy = 0, lp = 82, lb = -38, pp = 88, pb = -38, nl = 0, nlb = 12, np = 0, npb = 12 }, -- łapy skrzyżowane
	SKOK = { tp = 34, ty = 0, tr = 0, gp = 26, gy = 0, lp = -62, lb = 30, pp = -62, pb = 30, nl = 30, nlb = 6, np = -30, npb = 6 },
	ZAMACH = { tp = -14, ty = -24, tr = 0, gp = 6, gy = 0, lp = 70, lb = 50, pp = -60, pb = 60, nl = 24, nlb = 10, np = -72, npb = 6 },
	KOP = { tp = -34, ty = 22, tr = 0, gp = 28, gy = 0, lp = -40, lb = 80, pp = 30, pb = 84, nl = -34, nlb = 10, np = 124, npb = 0 },
	RZUT = { tp = -30, ty = 10, tr = 0, gp = -14, gy = 0, lp = 150, lb = 50, pp = 130, pb = 60, nl = 50, nlb = 24, np = 80, npb = 24 }, -- (obrona) odrzucony
	SIEDZI = { tp = -6, ty = 0, tr = 0, gp = -6, gy = 0, lp = 10, lb = 34, pp = 10, pb = 34, nl = 84, nlb = 10, np = 84, npb = 10 },
	SIADL = { tp = 12, ty = 0, tr = 0, gp = -2, gy = 0, lp = 26, lb = 20, pp = 26, pb = 20, nl = 80, nlb = 22, np = 80, npb = 22 },
	HURA = { tp = -10, ty = 0, tr = 0, gp = 12, gy = 0, lp = 160, lb = 26, pp = 160, pb = 26, nl = 0, nlb = 14, np = 0, npb = 14 },
	UKLON = { tp = 40, ty = 0, tr = 0, gp = 26, gy = 0, lp = -20, lb = 12, pp = -20, pb = 12, nl = 0, nlb = 4, np = 0, npb = 4 },
}
function K.miedzy(a, b, x)
	local w = {}
	for n, v in a do w[n] = v + (b[n] - v) * x end
	return w
end
local function kat(p, b) return KAT(rad(p), 0, 0) * KAT(0, 0, rad(b)) end
local function tulow(poza) return KAT(rad(-poza.tp), 0, 0) * KAT(0, rad(poza.ty), 0) * KAT(0, 0, rad(poza.tr)) end
local PODESZWA = V3(0.10, -5.2 * Dane.krok, -0.8 * Dane.krok) -- pod środkiem prawej stopy, od stawu nogi
function K.kopie(cel, kier, gora, skala, poza)
	local st = CF(ST.Tulow) * tulow(poza) * CF(ST.NogaP - ST.Tulow) * kat(poza.np, poza.npb) * PODESZWA
	local pr = kier:Cross(gora).Unit
	return CFrame.fromMatrix(cel, pr, pr:Cross(kier)) * CF(-st * skala)
end

function K.nowy(dom)
	local s = setmetatable({ cz = {}, wl = false }, K)
	for _, d in Dane.siatki do
		local m = Mix.czesc(Dane, d.kosc):Clone()
		m.Name, m.Transparency, m.Parent = "Cien" .. d.kosc, 1, dom
		s.cz[d.kosc] = { m = m, b = m.Size }
	end
	return s
end
function K:schowaj()
	if not self.wl then return end
	self.wl = false
	for _, c in self.cz do c.m.Transparency = 1 end
end
local KONCZYNY = { { "RekaL", "lp", "lb", -1 }, { "RekaP", "pp", "pb", 1 }, { "NogaL", "nl", "nlb", -1 }, { "NogaP", "np", "npb", 1 } }
function K:ustaw(cf, skala, poza, o)
	if skala < 0.04 then return end
	self.uzyty = true -- Strzal.luau chowa klony, których w tej klatce nikt nie ustawił
	if not self.wl then
		self.wl = true
		for _, c in self.cz do c.m.Transparency = 0 end
	end
	skala = math.round(skala * 100) / 100
	if self.skala ~= skala then
		self.skala, self.otw = skala, nil
		for _, c in self.cz do c.m.Size = c.b * skala end
	end
	local otw = max(0.04, math.round((o.oko or 1) * 20) / 20)
	if self.otw ~= otw then
		self.otw = otw
		local b = self.cz.Oczy.b
		self.cz.Oczy.m.Size = V3(b.X, b.Y * otw, b.Z) * skala
	end
	local cz = self.cz
	local T = cf * CF(ST.Tulow * skala) * tulow(poza)
	local function poloz(n, x)
		L.stan(cz[n].m, x)
		if cz[n .. "O"] then L.stan(cz[n .. "O"].m, x) end
	end
	local function od(n) return T * CF((ST[n] - ST.Tulow) * skala) end
	poloz("Tulow", T)
	local G = od("Glowa") * KAT(0, rad(poza.gy), 0) * KAT(rad(poza.gp), 0, 0)
	poloz("Glowa", G)
	poloz("Oczy", G * CF((ST.Oczy - ST.Glowa) * skala))
	for _, k in KONCZYNY do poloz(k[1], od(k[1]) * kat(poza[k[2]], poza[k[3]] * k[4])) end
	local t, w = o.t or 0, o.wiatr or 0.3
	for i, n in { "Szal1", "Szal2" } do
		poloz(n, od(n) * KAT(rad(62 * (1 - w) + (6 + 8 * w) * sin(t * (4 + 7 * w) + i * 1.7) - 12 * w), rad((if i == 1 then -14 else 12) + 10 * sin(t * (3 + 5 * w) + i)), 0))
	end
	self.glowa, self.srodek = G, T.Position
end
-- o ile obrócić głowę, żeby twarz było widać z punktu `cel` (najwyżej `maks` stopni)
function K.zerka(cf, cel, maks)
	local d = cf:PointToObjectSpace(cel)
	return math.clamp(math.deg(math.atan2(-d.X, -d.Z)), -maks, maks)
end
return K
