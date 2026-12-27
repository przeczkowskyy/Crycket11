--!native
--!optimize 2
-- High Noon: gdzie na boisku biegnie ulica, gdzie stoją domki i kotek. Liczy się od razu NA BOISKU i zależy tylko od t i miejsca strzału.
-- Korzystają z tego Strzal.luau (rysuje) i Kot.luau (stoi). Osobny plik, bo Uklad wymaga Kota, a Strzal wymaga Układu. Miejsce ustawia Strzal.luau (T.ustaw).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko = L.gladko
local V3 = Vector3.new
local sin, cos = math.sin, math.cos
local Y, POZIOM = Vector3.yAxis, V3(1, 0, 1)
local T = {}
local GOL = Czas.GOL
local TE = if GOL then Czas.U2 else 99
T.TUP = 0.50 -- but uderza w ziemię: rusza ulica i domki
T.OCZY0, T.OCZY1 = 1.66, 2.36 -- zbliżenie na zmrużone oczy
T.KAP0, T.KAP1 = TE + 0.04, 12.66 -- (gol) kapelusz odlatuje i ląduje na głowie
T.IDZIE = if GOL then 14.05 else 13.55 -- kotek wraca na swoje miejsce
T.BOK = 13.5 -- fasady domków tak daleko od środka ulicy
local WYS_KAP = 4.4

function T.ustaw(G, kier, S, PK, BRAMA)
	T.G, T.KI, T.NI, T.S = G, kier, V3(-kier.Z, 0, kier.X), S
	T.PK, T.D = PK, ((PK - S) * POZIOM):Dot(kier)
	local NB, XB = BRAMA.ZVector, BRAMA.XVector
	local fi = math.atan2(-kier:Dot(XB), -kier:Dot(NB))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	local pat = -(NB * cos(psi) + XB * sin(psi)) -- dokąd patrzy kamera w siłowaniu (ten sam wzór co w init.luau)
	T.PAT, T.PRAWO = pat, pat:Cross(Y)
	T.SG = if pat:Cross(kier).Y < 0 then 1 else -1 -- 1: kamera kończy po prawej stronie toru piłki
	-- domki: { środek fasady, dokąd patrzy, rodzaj, chwila }
	T.DOMY = {}
	local P0 = PK * POZIOM
	local kam = P0 - pat * 32
	local krok = math.clamp((T.D + 4) / 4, 13, 18)
	local nr = 0
	for i = 0, 5 do
		for _, str in { 1, -1 } do
			local dl = -5 + krok * i + (if str > 0 then 0 else 4)
			local p = S * POZIOM + kier * dl + T.NI * (str * T.BOK)
			local q = p + T.NI * (str * 3) - kam -- nic nie może stanąć między kamerą wyniku a bramką
			local gl, bok = q:Dot(pat), math.abs(q:Dot(T.PRAWO))
			local zaslania = gl > -9 and gl < 38 and bok < 0.62 * math.max(0, gl) + 9
			if dl < T.D - 2 and not zaslania and nr < 6 then
				nr += 1
				table.insert(T.DOMY, { p = p, d = T.NI * -str, r = if (i + (if str > 0 then 0 else 1)) % 2 == 0 then "A" else "B", t = 0.62 + 0.012 * math.max(0, dl) })
			end
		end
	end
	for i, d in { { 13, 19.5, "A" }, { 11, -19, "B" }, { 7, 32, "B" }, { 5, -31, "A" } } do -- przy bramce: widać je w siłowaniu i po golu
		local p = P0 + pat * d[1] + T.PRAWO * d[2]
		table.insert(T.DOMY, { p = p, d = (-pat - T.PRAWO * (0.45 * math.sign(d[2]))).Unit, r = d[3], t = 0.9 + 0.08 * i })
	end
	-- gdzie stoi kotek, gdy kamera jest już pod bramką: z lewej strony kadru, tyłem do bramki
	T.P1 = P0 - pat * (if GOL then 9.5 else 8.2) - T.PRAWO * 5.6
	local tw = (T.PRAWO * 0.34 - pat * 0.94).Unit
	local k = -0.66 -- pozy skręcają tułów o ok. 38° w prawo
	T.F1 = (tw * cos(k) + V3(-tw.Z, 0, tw.X) * sin(k)).Unit
	T.O1 = T.P1 + T.F1 * 1.7
end
-- KOTEK: miejsce (O), przód, prawo (na boisku), 0–1 czy jest już pod bramką. Przeskakuje tam, gdy zasłaniają go plansze starcia.
function T.kotek(t)
	local j = gladko(6.3, 7.3, t) * (1 - gladko(T.IDZIE, T.IDZIE + 0.7, t))
	if j <= 0 then return T.G, T.KI, T.NI, 0 end
	local f = T.KI:Lerp(T.F1, j)
	f = if f.Magnitude > 0.05 then f.Unit else T.F1
	return T.G:Lerp(T.O1, j) + Y * (4 * j * (1 - j) * 5), f, V3(-f.Z, 0, f.X), j
end
-- KAPELUSZ w powietrzu: przesunięcie (na boisku) i obroty; nil, gdy siedzi na głowie
function T.kapelusz(t)
	if t <= T.KAP0 or t >= T.KAP1 then return nil end
	local x = (t - T.KAP0) / (T.KAP1 - T.KAP0)
	local w = 1 - (1 - x) ^ 1.25 -- wystrzela szybko, spada spokojniej
	local h = 4 * w * (1 - w)
	return Y * (WYS_KAP * h) + T.PRAWO * (7.2 * sin(math.pi * x ^ 0.7)) - T.PAT * (1.0 * h), 6 * math.pi * w, 2 * math.pi * gladko(0, 0.85, x)
end
return T
