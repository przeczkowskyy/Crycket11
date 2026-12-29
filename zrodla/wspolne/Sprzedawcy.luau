--!optimize 2
-- SPRZEDAWCY za ladami sklepów: kotek gracza z innym futrem, strojem i nakryciem głowy. Patrzy na gracza, macha mu łapą, a z nudów podskakuje.
--   Sprzedawcy.wzory(kl, oddech)                 -- nakrycia głowy; kl: wzory placu (Bryly.klocki)
--   local k = Sprzedawcy.nowy(dom, kl, "buty")   -- oddaje klatki; k.czesci: wszystkie części kotka (znikają razem ze sklepem), k.p.dom: jego folder
--   Sprzedawcy.ustaw(k, t, dt, gracz)            -- co klatkę; gracz: punkt w układzie lobby
local RS = game:GetService("ReplicatedStorage")
local D = require(script.Parent.LobbyDane)
local Swiat = require(script.Parent.Swiat)
local Postac = require(script.Parent.Postac)
local B = require(script.Parent:WaitForChild("Strefy"):WaitForChild("Bryly"))
local DaneKota = require(RS:WaitForChild("Pojedynek"):WaitForChild("Ataki"):WaitForChild("klebek"):WaitForChild("DaneKota"))
local V3, CF, RGB, KAT = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local sin, pi, abs, max, min, exp = math.sin, math.pi, math.abs, math.max, math.min, math.exp
local TAU = 2 * pi
local WIEKSZY = 1.25 -- sprzedawca jest większy od gracza, żeby było go widać z placu
local ZA_LADA = { Tail = true, TailTip = true } -- tego nie widać zza lady, więc tych części nie ma
for _, n in { "Left", "Right" } do for _, c in { "UpperLeg", "LowerLeg", "Foot" } do ZA_LADA[n .. c] = true end end
local M = {}

---------------------------------------------------------------- wygląd
-- barwy w DaneKota: 1 futro, 2 pręgi, 3 pyszczek i brzuch, 7 środek ucha, 8 ubranie, 9 dodatki, 12 i 13 szalik, 14 brwi
local KOTY = {
	buty = { czapa = "czapka", futro = "7C8FB8", pregi = "566892", jasne = "F2F6FF", stroj = "FF5A5E", dodatki = "FFD24A", ucho = "F2A7B8", szal = { "D9373F", "FF5A5E" }, brwi = "3C4870" },
	bramki = { czapa = "opaska", futro = "FFF3E6", pregi = "F0C596", jasne = "FFFFFF", stroj = "36B25C", dodatki = "FFFFFF", ucho = "F7A7A7", szal = { "1F8A46", "36B25C" }, brwi = "B98A5C" },
	notatniki = { czapa = "biret", futro = "4C4070", pregi = "352B54", jasne = "D9CCF5", stroj = "8A5CF0", dodatki = "FFD24A", ucho = "E08BC0", szal = { "D99A2E", "FFC94A" }, brwi = "FFD24A" },
}
local CZAPY = {}
function CZAPY.czapka(w)
	w("czapa", RGB(255, 88, 92)):cien(0.84, 1):kula(CF(0, 2.28, 0.05), V3(2.5, 1.5, 2.3), 14, 7):pudlo(CF(0, 2.24, -1.5) * KAT(-0.10, 0, 0), V3(1.9, 0.18, 1.3), 0.09, 2)
	w("guzik", RGB(255, 250, 250)):kula(CF(0, 3.02, 0.05), V3(0.4, 0.26, 0.4), 8, 4):lapa(CF(0, 2.62, -0.86) * KAT(0.5, 0, 0) * B.NA_PRZOD, 0.34, 0.12, 7)
end
function CZAPY.opaska(w) -- opaska trenera
	w("czapa", RGB(54, 178, 92)):cien(0.84, 1):placek(CF(), B.prost(1.40, 1.24, 0.5, 4), { { 0, 1.86 }, { 0.08, 1.92 }, { 0.08, 2.26 }, { 0, 2.32 } }, false)
	w("biel", RGB(255, 250, 250)):placek(CF(), B.prost(1.40, 1.24, 0.5, 4), { { 0.06, 2.0 }, { 0.12, 2.03 }, { 0.12, 2.14 }, { 0.06, 2.17 } }, false)
end
function CZAPY.biret(w) -- biret z chwostem i okulary
	w("czapa", RGB(62, 40, 120)):cien(0.8, 1):walec(CF(0, 2.45, 0.05), 1.1, 0.7, 0.1, 14):pudlo(CF(0, 2.86, 0.05) * KAT(0, pi / 4, 0), V3(2.5, 0.2, 2.5), 0.09)
	w("zlote", RGB(255, 196, 72)):kula(CF(0, 3.0, 0.05), V3(0.36, 0.24, 0.36), 8, 4):rura({ V3(0, 3.0, 0.05), V3(0.9, 3.0, -0.5), V3(1.5, 2.8, -0.75), V3(1.6, 2.2, -0.8) }, 0.07, 5):walec(CF(1.6, 2.0, -0.8), 0.17, 0.6, 0.06, 8)
	for _, x in { -1, 1 } do w("zlote"):obrecz(CF(0.69 * x, 1.42, -1.36) * KAT(pi / 2, 0, 0), 0.52, 0.075, 18, 5) end
	w("zlote"):rura({ V3(-0.18, 1.45, -1.36), V3(0, 1.5, -1.38), V3(0.18, 1.45, -1.36) }, 0.07, 5)
end

---------------------------------------------------------------- budowa
function M.wzory(kl, oddech)
	for n, f in CZAPY do
		oddech()
		kl.wzor(n, f)
	end
end
function M.szykuj(dom, id) -- sam kotek, w tle; zwraca { p = kotek } albo { blad = … }, gdy skończy
	local st, barwy = KOTY[id], table.clone(DaneKota.barwy)
	barwy[1], barwy[2], barwy[3], barwy[7], barwy[8], barwy[9] = st.futro, st.pregi, st.jasne, st.ucho, st.stroj, st.dodatki
	barwy[12], barwy[13], barwy[14] = st.szal[1], st.szal[2], st.brwi
	local w = {}
	local stara = Postac.SKALA
	Postac.SKALA = stara * WIEKSZY -- skala jest czytana od razu, na początku budowy, więc zaraz wraca zwykła
	task.spawn(function()
		local ok, x = pcall(Postac.nowa, { kosci = DaneKota.kosci, siatki = DaneKota.siatki, barwy = barwy, bez = ZA_LADA }, dom, false)
		if ok then w.p = x else w.blad = x end
	end)
	Postac.SKALA = stara
	return w
end
function M.nowy(dom, kl, id, w) -- w: wynik M.szykuj, gdy kotek zaczął powstawać wcześniej
	w = w or M.szykuj(dom, id)
	while not w.p and not w.blad do task.wait() end
	if w.blad then error(w.blad, 0) end
	local st, p = KOTY[id], w.p
	p.cien.Transparency = 1
	for _, o in p.oczy do o.lid.Color = Color3.fromHex(st.futro) end
	-- nakrycie głowy chodzi razem z kotkiem, więc wypada z listy nieruchomych części placu
	local od = #kl.cz
	local glowa = kl.daj(st.czapa, CF(), WIEKSZY).cz
	for i = #kl.cz, od + 1, -1 do kl.cz[i], kl.cf[i] = nil, nil end
	local czesci = {}
	for _, c in p.cz do table.insert(czesci, c.m) end
	for _, c in glowa do
		c.Parent = p.dom
		table.insert(czesci, c)
	end
	return { p = p, glowa = glowa, czesci = czesci, cf = D.SKLEPY[id].kasa, macha = 0, f = #id * 1.7, wzrok = 0 }
end

---------------------------------------------------------------- co klatkę
local RAMIE = { "RightUpperArm", "RightLowerArm", "RightHand" }
function M.ustaw(k, t, dt, gracz)
	local p = k.p
	local d = k.cf:PointToObjectSpace(gracz)
	local r = (d * V3(1, 0, 1)).Magnitude
	local wzrok = if r < 34 then math.clamp(math.atan2(-d.X, -d.Z), -1, 1) else 0.5 * sin(t * 0.5 + k.f)
	k.macha += ((if r < 20 then 1 else 0) - k.macha) * (1 - exp(-dt * 5))
	k.wzrok += (wzrok - k.wzrok) * (1 - exp(-dt * 4))
	local x = (t * 0.21 + k.f) % 1
	local hop = 0.35 * max(0, sin(min(1, x * 8) * TAU)) * (if x < 1 / 8 then 1 else 0) * (1 - k.macha) -- co kilka sekund podskakuje z nudów
	p:ustaw(Swiat.lobby() * k.cf, { t = t + k.f, dt = dt, wzrok = k.wzrok, skok = hop + 0.10 * k.macha * abs(sin(t * 5)) })
	if k.macha > 0.02 then -- macha prawą łapą
		local m = k.macha
		p:_reka(p.R, "Right", -8 + 172 * m, 12 + m * (14 + 24 * sin(t * 9)), 22 + m * 12 * sin(t * 9 + 0.8), 0)
		for _, c in p.cz do if table.find(RAMIE, c.k) then c.m.CFrame = p.R[c.k] end end
	end
	for _, c in k.glowa do c.CFrame = p.R.Head end
end
return M
