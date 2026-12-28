-- Ekran gry nad salą ROYAL ORB: prawdziwy sklep i RobuxPokaz.luau, a zamiast KulaKrola.luau odtwarzacz tego, co policzył pierwszy przebieg (kamera, napisy, miejsca nad głowami).
-- Uruchamia go podglad_kuli.py --ekran: przed tym plikiem stoją DANE (wiersze K| i N|), SCENY (co wypadło) i URZ (szerokość, wysokość, dotyk, pad).
local Oferta = require(CR.Oferta)
uslugi.RunService = { IsStudio = function() return true end }
uslugi.MarketplaceService = { GetProductInfoAsync = function() return nil end, PromptProductPurchase = function() end, PromptGamePassPurchase = function() end, PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal() }
uslugi.GroupService = { PromptJoinAsync = function() return Enum.GroupMembershipStatus.Joined end }
workspace.GetServerTimeNow = function() return 1000 + T end
kamera.Focus, kamera.CameraType = CFrame.new(), Enum.CameraType.Custom

-- nagranie: [scena] = { kl = { { nr, t, cf, fov, etyk } }, nap = { { t, co, dane } }, koniec }
local NAGR = {}
local function liczby(s) local w = {} for x in s:gmatch("[^ ]+") do table.insert(w, tonumber(x)) end return w end
for w in DANE:gmatch("[^\n]+") do
	local p = w:split("|")
	local nr = tonumber(p[2])
	NAGR[nr] = NAGR[nr] or { kl = {}, nap = {} }
	if p[1] == "K" then
		local e = {}
		for _, x in p[7]:split(";") do
			local q = x:split(",")
			if #q == 8 then table.insert(e, { i = tonumber(q[1]), id = q[2], dochod = tonumber(q[3]), klasa = tonumber(q[4]), od = tonumber(q[5]), p = Vector3.new(tonumber(q[6]), tonumber(q[7]), tonumber(q[8])) }) end
		end
		table.insert(NAGR[nr].kl, { nr = tonumber(p[3]), t = tonumber(p[4]), cf = CFrame.new(table.unpack(liczby(p[5]))), fov = tonumber(p[6]), etyk = e })
	elseif p[1] == "N" then
		local d = {}
		for _, x in p[5]:split(",") do
			local a, b = x:match("^(%w+)=(.*)$")
			if a then d[a] = if b == "true" then true elseif b == "false" then false else tonumber(b) or b end
		end
		table.insert(NAGR[nr].nap, { tonumber(p[3]), p[4], d })
	elseif p[1] == "X" then
		NAGR[nr].koniec = tonumber(p[3])
	end
end
local KK = {}
KK.__index = KK
local gra
function KK.gotowe() return true end
function KK.buduje() return false end
function KK.przygotuj() end
function KK.graj(o)
	gra = setmetatable({ t = 0, o = o, d = NAGR[SCENY.teraz], zgl = 1, kl = 1 }, KK)
	return gra
end
function KK:ustaw(dt)
	self.t += dt
	local kl = self.d.kl
	while kl[self.kl + 1] and kl[self.kl].t < self.t - 1e-4 do self.kl += 1 end
	while self.d.nap[self.zgl] and self.d.nap[self.zgl][1] <= self.t + 1e-4 do
		local n = self.d.nap[self.zgl]
		self.zgl += 1
		self.o.napis(n[2], n[3])
	end
	return self.t >= self.d.koniec - 1e-4
end
function KK:kamera() local q = self.d.kl[self.kl] return q.cf, q.fov end
function KK:etykiety() return self.d.kl[self.kl].etyk end
function KK:przyspiesz() self:ustaw(self.d.koniec + 0.6 - self.t) end
function KK:usun() end
local dom = Instance.new("Folder")
modul(dom, "KulaKrola", function() return KK end)
INT.Parent = dom

local st = { monety = 5e6, sila = 1240000, poziom = 32, xp = 22, xpMax = 40, buty = {}, but = nil, bramki = {}, bramka = "bramka05", notesy = { "notes1" }, skille = { klebek = 1, lod = 1 }, skill = "klebek", zagroda = {}, plecak = {}, miejsca = 5, dochod = 1450,
	kule = 0, przepustki = {}, najlepszy = 270e3, losoweWolno = true, losoweZakaz = false, grupa = false, premiaDo = 0, kupione = false, samouczek = 0, gole = 3, golePasy = {}, poznane = {} }
local r
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(_, co, x)
		if co ~= "otworz" then return true, {} end
		local s, w = SCENY[SCENY.teraz], {}
		for i, id in s.z do w[i] = { uid = "k" .. i, id = id, dochod = s.dochod[id] } end
		st.kule -= x
		return true, { zwierzaki = w, kule = st.kule }
	end,
	zmiana = function() Interfejs.ekran(if r and r.otwarte then "" else "lobby") end,
})
for _, n in { "Robux", "SklepRobux" } do Interfejs.B.konteksty[n].Parent = PG end
local function ruch(ile) for _ = 1, ile do czas(1 / 60) Interfejs.klatka(T, 1 / 60) r:klatka(T) end end
ekran(URZ[1], URZ[2], URZ[3], URZ[4])
local sk = Interfejs.B.skala(kamera.ViewportSize)
r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, URZ[3])
r:stan(st, st)
Interfejs.ekran("lobby")
for i, s in SCENY do
	if type(i) ~= "number" then continue end
	SCENY.teraz = i
	st.kule = #s.z + s.zostalo
	r:stan(st, st)
	if not r.otwarte then ruch(20) r:otworz("orbs") ruch(75) end
	r:_otworzKule(#s.z)
	if not r.pokaz.k then error("ekran nie zaczął sceny 3D") end
	for _, q in NAGR[i].kl do
		while gra.t < q.t - 1e-4 do
			local d = math.min(1 / 60, q.t - gra.t)
			czas(d) Interfejs.klatka(T, d) r:klatka(T)
		end
		zdjecie(tostring(q.nr))
	end
	if not (SCENY[i + 1] and not SCENY[i + 1].wjazd) then r:zamknij() ruch(5) end -- „!”: następne kule prosto z przycisku OPEN MORE
end
