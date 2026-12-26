--!optimize 2
-- RULETKA: kotek stawia łapę na piłce, obraca się z nią o 360° i wychodzi z piłką przy nodze. Liczby: Katalog.RULETKA.
--   local r = Ruletka.nowa(Katalog.RULETKA)          sam ruch, na zwykłych liczbach; ten sam kod gra w narzedzia/obroncy_test/uruchom.py
--   r:gotowa() → czy wolno   r:start(kx, kz, strona, a, d, y)   r:krok(dt) → true w chwili, gdy obrót się skończył   r:przerwij() → kąt, w którym stanął
--   r.trwa (czy się kręci), r.obrot (dodatek do kąta kotka), r:chroni(), r:kierunek(dt, cx, cz), r:pilka() → kąt, odległość, wysokość względem przodu kotka
--   r:unik() ktoś się nabrał: krótsze odnowienie     r:odnowa() → 0–1 (0 = gotowa), sekundy
--   local k = Ruletka.kurz(rodzic)                   kostki spod łap i smuga za piłką; miejsca w układzie boiska
--   k:rusza(t, p)   k:smuga(t, p)   k:unik(t, p)   k:ustaw(t, C)
local R = {}
R.__index = R
local sin, cos, min, max, pi, atan2 = math.sin, math.cos, math.min, math.max, math.pi, math.atan2
local DAL, RP = 1.8, 0.90 -- jak daleko od środka kotka krąży piłka i jej promień
local CHWYTA = 0.11 -- tyle sekund piłka dojeżdża z miejsca, w którym była, pod łapę

function R.nowa(liczby)
	return setmetatable({ L = liczby, trwa = false, t = 0, obrot = 0, czeka = 0, zCzego = 1, kx = 0, kz = -1, strona = 1 }, R)
end
function R:gotowa() return not self.trwa and self.czeka <= 0 end
-- kx, kz: kierunek ucieczki (długość 1); strona: 1 w lewo, −1 w prawo; a, d, y: gdzie jest piłka względem przodu kotka (kąt, odległość, wysokość)
function R:start(kx, kz, strona, a, d, y)
	self.trwa, self.t, self.obrot = true, 0, 0
	self.kx, self.kz, self.strona, self.a, self.d, self.y = kx, kz, strona, a, d, y
	self.czeka, self.zCzego = self.L.odnowienie, self.L.odnowienie
end
function R:krok(dt)
	self.czeka = max(0, self.czeka - dt)
	if not self.trwa then return false end
	self.t += dt
	local x = min(1, self.t / self.L.trwa)
	self.obrot = self.strona * 2 * pi * x * x * (3 - 2 * x)
	if x < 1 then return false end
	self.trwa, self.obrot = false, 0 -- pełny obrót to znów ten sam kąt
	return true
end
function R:przerwij() -- strzał, strata piłki, wyjście z pasa
	local o = self.obrot
	self.trwa, self.obrot = false, 0
	return o
end
function R:chroni() return self.trwa and self.t >= self.L.chroni[1] and self.t <= self.L.chroni[2] end
function R:kierunek(dt, cx, cz) -- gracz może w obrocie lekko skręcić
	if cx * cx + cz * cz > 0.09 then
		local k = atan2(-self.kx, -self.kz)
		local r = (atan2(-cx, -cz) - k + pi) % (2 * pi) - pi
		k += math.clamp(r, -self.L.skret * dt, self.L.skret * dt)
		self.kx, self.kz = -sin(k), -cos(k)
	end
	return self.kx, self.kz
end
function R:pilka()
	local x = min(1, self.t / CHWYTA)
	x = x * x * (3 - 2 * x)
	return self.a * (1 - x), self.d + (DAL - self.d) * x, self.y + (RP - self.y) * x
end
function R:unik()
	self.czeka = min(self.czeka, max(0, self.L.poUniku - self.t))
end
function R:odnowa() return self.czeka / self.zCzego, self.czeka end

---------------------------------------------------------------- kostki: nic nie prześwituje, rzecz znika, bo maleje
local ILE = 30
local KURZ, SMUGA, ZLOTO = { "FFFCF4", "F0E6D2", "FFFCF4" }, { "FFFCF4", "9FE8FF", "5CC4F2" }, { "FFD35A", "FFF3C4", "F2A53A" }
local Q = {}
Q.__index = Q
function R.kurz(rodzic)
	local k = setmetatable({ cz = {}, nr = 0, zywe = -1, smugaOd = -9 }, Q)
	local dom = Instance.new("Folder")
	dom.Name = "Ruletka"
	for i = 1, ILE do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Material, p.Transparency = "Kostka", Vector3.one, Enum.Material.SmoothPlastic, 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		k.cz[i] = { p = p, od = -9, trwa = 1 }
	end
	dom.Parent = rodzic
	k.dom, k.barwy = dom, {}
	for _, z in { KURZ, SMUGA, ZLOTO } do
		local b = {}
		for i, h in z do b[i] = Color3.fromHex(h) end
		k.barwy[z] = b
	end
	return k
end
function Q:_rzuc(t, zestaw, x, v, r, trwa, spada)
	self.nr = self.nr % ILE + 1
	local q = self.cz[self.nr]
	q.od, q.x, q.v, q.r, q.trwa, q.g, q.k = t, x, v, r, trwa, spada, self.nr * 1.3
	q.p.Color, q.p.Transparency = self.barwy[zestaw][self.nr % 3 + 1], 0
	self.zywe = max(self.zywe, t + trwa)
end
local function pierscien(self, t, p, zestaw, ile, v, w, r, trwa)
	for i = 1, ile do
		local a = (i + 0.4 * math.random()) / ile * 2 * pi
		local d = Vector3.new(cos(a), 0, sin(a))
		self:_rzuc(t, zestaw, p + d * 0.7 + Vector3.new(0, 0.25, 0), d * v + Vector3.new(0, w * (0.7 + 0.6 * math.random()), 0), r * (0.8 + 0.4 * math.random()), trwa, 16)
	end
end
function Q:rusza(t, p) pierscien(self, t, p, KURZ, 8, 5, 3.2, 0.5, 0.45) end
function Q:unik(t, p) pierscien(self, t, p + Vector3.new(0, 1.2, 0), ZLOTO, 12, 9, 7, 0.55, 0.6) end
function Q:smuga(t, p) -- co chwilę kostka tam, gdzie jest piłka: razem widać łuk
	if t - self.smugaOd < 0.026 then return end
	self.smugaOd = t
	self:_rzuc(t, SMUGA, p, Vector3.zero, 0.62, 0.34, 0)
end
function Q:ustaw(t, C) -- C: układ boiska w świecie
	if self.zywe < 0 then return end
	if t > self.zywe then self.zywe = -1 end
	for _, q in self.cz do
		if not q.x then continue end
		local e = t - q.od
		local u = e / q.trwa
		if u < 0 or u >= 1 then
			q.x, q.p.Transparency = nil, 1
			continue
		end
		local r = max(0.02, q.r * min(1, 0.45 + u / 0.15) * (1 - u * u))
		local m = q.x + q.v * e - Vector3.new(0, 0.5 * q.g * e * e, 0)
		q.p.Size = Vector3.new(r, r, r)
		q.p.CFrame = C * CFrame.new(m.X, max(m.Y, r / 2), m.Z) * CFrame.Angles(0, q.k + e * (if q.g > 0 then 4 else 0), 0)
	end
end
return R
