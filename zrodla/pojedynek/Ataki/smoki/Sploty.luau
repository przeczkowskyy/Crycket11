--!native
--!optimize 2
-- Twin Dragons: szyny, po których pełzną oba smoki, tor piłki i miejsce kotka. Wszystko liczy się od razu NA BOISKU i zależy tylko od t i miejsca strzału.
-- Każdy smok ma jedną krzywą: spod murawy przez zwinięty krąg w literę S, dalej podwójną spiralą wokół toru piłki, a po golu nad bramką, w jej środek i z powrotem w górę.
-- Krzywa jest mierzona w studach, więc smok nigdzie się nie rozciąga: głowa jest w s, każdy człon ODS studów dalej.
-- Osobny plik, bo Uklad wymaga Kota, a Strzal wymaga Układu. Wymiary sceny i miejsce gracza podaje Strzal.luau.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, wyjscie, mix, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.klucze
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local T = {}
local GOL, U1, KON, PEK = Czas.GOL, Czas.U1, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM
T.PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
T.ILE, T.ODS = 27, 1.06 -- członów, odstęp
T.WSTAJE, T.STOJA = 0.45, 1.95 -- wyrastają z kręgów; stoją i patrzą na siebie
T.OPLOT = 3.72 -- od tej chwili głowy lecą razem z piłką
T.NIOSA = 4.0 -- o tyle głowa zostaje za piłką: pysk sięga obok niej
T.ZEJSCIE = if GOL then 13.96 else 13.38 -- kotek wraca na swoje miejsce

---------------------------------------------------------------- przełożenie sceny na boisko i z powrotem (te same wzory co w init.luau i Klocki.luau)
local w -- wymiary sceny: { B0, F, PK, BRAMA, O }
local A, DLP
local function waga(p)
	local x = math.clamp(((p - w.B0):Dot(w.F) / DLP - 0.16) / 0.70, 0, 1)
	return x * x * (3 - 2 * x)
end
function T.scena(q) -- punkt na boisku → punkt sceny
	local a, b, p = 0, 1, q
	local X0, Z0, O0 = A.XVector, A.ZVector, A.Position
	for _ = 1, 16 do
		local s = (a + b) / 2
		local xx, xz, zx, zz = mix(X0.X, 1, s), mix(X0.Z, 0, s), mix(Z0.X, 0, s), mix(Z0.Z, 1, s)
		local dx, dz = q.X - O0.X * (1 - s), q.Z - O0.Z * (1 - s)
		local wyz = xx * zz - zx * xz
		if abs(wyz) < 0.02 then wyz = 0.02 end
		p = V3((dx * zz - zx * dz) / wyz, q.Y, (xx * dz - dx * xz) / wyz)
		if waga(p) > s then a = s else b = s end
	end
	return p
end
function T.wymiary(x) w = x end

---------------------------------------------------------------- droga piłki po murawie: q = 0 pod piłką strzelca, DR pod piłką w obronie
local function droga(q)
	local u = q / T.DR
	if u <= 0 then return T.BP + T.KI * q end
	if u >= 1 then return T.PK0 + T.KK * (q - T.DR) end
	local v = 1 - u
	return T.BP * (v * v * v) + T.P1 * (3 * v * v * u) + T.P2 * (3 * v * u * u) + T.PK0 * (u * u * u)
end
T.droga = droga
local function kier(q) return (droga(q + 0.25) - droga(q - 0.25)).Unit end
T.kier = kier
local function os(q) -- oś spirali: tędy leci piłka
	local u = math.clamp(q / T.DR, 0, 1)
	return droga(q) + Y * (if u < 0.35 then mix(T.B.Y, 5.0, gladko(0, 0.35, u)) else mix(5.0, T.PK.Y, gladko(0.70, 1, u)))
end
T.os = os
local JAZDA = { { U1, 0 }, { 3.40, 0.17 }, { 3.72, 0.27 }, { 4.10, 0.42 }, { 4.55, 0.70 }, { 4.84, 0.90 }, { KON, 1 } }
function T.gdzie(t) return T.DR * klucze(JAZDA, t, 2) end
function T.pilka(t) return os(T.gdzie(t)) end -- środek piłki na boisku od U1 do KON
local function zryw(t)
	local x = 0
	for _, s in T.PCHNIECIA do x = max(x, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return x
end
T.zryw = zryw

---------------------------------------------------------------- szyny: punkty kontrolne { miejsce, grzbiet } → gęsta krzywa z długością
local KROK = 0.5
local function szyna(pk, znaki) -- znaki: { numer punktu = nazwa }
	local r = { P = {}, G = {}, n = 0 }
	local dl, brak, pop = 0, 0, nil
	for i = 2, #pk - 2 do
		if znaki[i] then r[znaki[i]] = dl end
		local a, b, c, d = pk[i - 1], pk[i], pk[i + 1], pk[i + 2]
		local ile = math.ceil((c[1] - b[1]).Magnitude / 0.12)
		for j = 0, ile - 1 do
			local x = j / ile
			local x2, x3 = x * x, x * x * x
			local p = (b[1] * 2 + (c[1] - a[1]) * x + (a[1] * 2 - b[1] * 5 + c[1] * 4 - d[1]) * x2 + (b[1] * 3 - a[1] - c[1] * 3 + d[1]) * x3) / 2
			if pop then
				local od = (p - pop).Magnitude
				dl += od
				brak -= od
			end
			if brak <= 0 then
				r.n += 1
				r.P[r.n], r.G[r.n] = p, b[2]:Lerp(c[2], x)
				brak += KROK
			end
			pop = p
		end
	end
	r.dl = (r.n - 1) * KROK
	for i, n in znaki do if not r[n] then r[n] = r.dl end end
	return r
end
local function punkt(r, s) -- → miejsce, grzbiet
	local x = math.clamp(s / KROK, 0, r.n - 1.001)
	local i = x // 1
	return r.P[i + 1]:Lerp(r.P[i + 2], x - i), r.G[i + 1]:Lerp(r.G[i + 2], x - i)
end
T.punkt = punkt
-- zwinięty krąg i litera S; miejsca względem środka kręgu: na zewnątrz (od kotka), wysokość, w stronę bramki; potem grzbiet w tym samym układzie
local LITERA = {
	{ 2.5, -34, 0, 1, 0, 0 }, { 2.5, -22, 0, 1, 0, 0 }, { 2.5, -11, 0, 1, 0, 0 }, { 2.5, -3.4, 0, 1, 0, 0 }, { 1.8, 0.2, 1.7, 1, 1, 0 }, { 0, 1.0, 2.5, 0, 1, 0.5 }, { -1.8, 1.1, 1.7, 0, 1, 0 }, { -2.5, 1.25, 0, -0.4, 1, 0 },
	{ -1.7, 1.45, -1.8, -0.3, 1, -0.4 }, { 0.2, 1.9, -2.5, 0, 1, -0.6 }, { 2.0, 2.7, -1.6, 0.8, 1, -0.3 }, { 1.9, 4.0, 0.2, 1, 0.5, 0 }, { 0.3, 5.4, 0.8, 1, 0.8, 0 }, { -0.4, 7.1, 0.5, 1, 0.1, 0 }, { 0.8, 8.8, 0.2, 1, -0.3, 0 }, { 1.7, 10.5, 0, 1, 0.2, 0 }, { 0.9, 12.0, 0, 0.5, 1, 0 }, { -0.9, 12.2, 0, 0, 1, 0 }, { -2.3, 11.5, 0.3, 0, 1, 0 },
}
local LEZY = 13 -- numer punktu, w którym zaczyna się litera
T.ODSTEP = 6.3 -- środek kręgu od piłki
local PRZECHYL = 0.72 -- przy piłce głowa od strony kamery jest niżej, druga wyżej, więc piłkę widać między nimi
local R0, R1 = 3.5, 2.75 -- promień spirali na początku i przy piłce w obronie
local function obrot(x) return x - 0.16 * (1 - exp(-x / 0.16)) end -- ostatni kawałek przy piłce jest prosty, żeby głowy patrzyły do przodu
function T.promien(q) return mix(R0, R1, gladko(0.4, 1, q / T.DR)) end
function T.miejsce(G)
	G *= POZIOM
	local PK, BRAMA = w.PK, w.BRAMA
	local k = ((PK - G) * POZIOM).Unit
	for _ = 1, 3 do -- to samo, co liczy Atak:naBoisku
		A = CF(G) * (CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, w.F):Inverse()) * CF(-w.O)
		k = ((PK - A * w.B0) * POZIOM).Unit
	end
	DLP = (PK - w.B0):Dot(w.F)
	T.G, T.KI, T.NI = G, k, V3(-k.Z, 0, k.X)
	T.B = A * w.B0
	T.PK, T.PK0, T.BRAMA = PK, PK * POZIOM, BRAMA
	T.BP = T.B * POZIOM
	T.DR = (T.PK0 - T.BP).Magnitude
	-- z której strony toru stanie kamera w siłowaniu (ten sam wzór co w init.luau): po tej samej stoi w locie, a tor skręca tak, żeby smoki było widać z boku
	local NB, XB = BRAMA.ZVector, BRAMA.XVector
	local fi = math.atan2(-k:Dot(XB), -k:Dot(NB))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	T.PSI = psi
	local pat = -(NB * cos(psi) + XB * sin(psi))
	T.SG = if pat:Cross(k).Y < 0 then 1 else -1 -- 1: kamera po prawej stronie toru
	local d = math.clamp(1.24 - math.acos(math.clamp(pat:Dot(k), -1, 1)), 0, 0.80) * T.SG
	T.KAM, T.RC = -pat, V3(-pat.Z, 0, pat.X) -- ku kamerze i w prawo ekranu
	T.KK = (k * cos(d) + T.NI * sin(d)).Unit
	local dl = min(8, 0.42 * T.DR)
	T.P1, T.P2 = T.BP + k * (0.40 * T.DR), T.PK0 - T.KK * dl
	T.BOK = if T.KK:Dot(XB) > 0 then -1 else 1 -- z tej strony bramki cieszy się kotek
	-- skok spirali: całe obroty między początkiem a piłką, więc głowy kończą po dwóch stronach piłki
	local QK = T.DR - T.NIOSA
	local ob = max(1, math.round((QK - 4.5) / 15))
	T.QK, T.SKOK = QK, max(10, (QK - 4.5) / ob)
	T.Q0 = QK - T.SKOK * ob
	T.S = {}
	for nr, bok in { -1, 1 } do -- 1 jadeit po lewej, 2 karmazyn po prawej
		local c = T.BP + k * 0.6 + T.NI * (bok * T.ODSTEP)
		T["C" .. nr] = c
		local pk, zn = {}, {}
		for i, z in LITERA do
			pk[i] = { c + T.NI * (bok * z[1]) + Y * z[2] + k * z[3], T.NI * (bok * z[4]) + Y * z[5] + k * z[6] }
		end
		zn[4], zn[#LITERA] = "sZiemia", "sGora"
		local q, dq = max(T.Q0, 2.5), 0.55
		T.Q1 = q
		local n = math.ceil((QK - q) / dq)
		for i = 0, n do
			local qq = mix(q, QK, i / n)
			local kk = kier(qq)
			local pr = V3(-kk.Z, 0, kk.X)
			local a = (if bok > 0 then 0 else pi) - T.SG * PRZECHYL + T.SG * (TAU * ob + PRZECHYL) * obrot((QK - qq) / T.SKOK) / obrot((QK - q) / T.SKOK)
			local g = pr * cos(a) + Y * sin(a)
			table.insert(pk, { os(qq) + g * T.promien(qq), g })
			if i == 0 then zn[#pk] = "sSpirala" end
		end
		zn[#pk] = "sPilka"
		local pz = (BRAMA:Inverse() * PK).Z
		local X = bok
		-- po golu: w górę nad piłką, skrzyżowanie nad poprzeczką, nurek za bramkę, pętla z tyłu i wielkie „C” z boku bramki, głową do środka
		for _, z in if GOL then {
			{ 2.5, 5.4, pz - 1.4, 0, 0.3, 1 }, { 2.4, 9.4, pz - 2.0, 0, 0, 1 }, { 1.3, 13.0, 3.2 + 0.8 * X, 0, 1, 0.6 }, { -1.0, 14.2, 0.4 + 1.4 * X, 0, 1, 0 }, { -2.4, 11.6, -2.6, 0, 0.7, -1 }, { -2.4, 6.2, -5.4, 0, 0.2, -1 }, { -1.4, 2.0, -7.4 - X, 0, 1, -0.6 },
			{ 2.4, 1.6, -9.0 - X, 0, 1, 0 }, { 8.0, 1.7, -8.2, 0, 1, -0.3 }, { 12.4, 2.6, -5.2, 0.5, 1, -0.3 }, { 14.2, 5.3, -2.8, 1, 0.3, 0 }, { 14.2, 8.8, -1.6, 1, 0, 0 }, { 12.7, 12.1, -1.0, 1, 0.5, 0 }, { 10.4, 14.1, -0.6, 0.3, 1, 0 }, { 7.8, 13.9, 0.2, -0.2, 1, 0 }, { 5.8, 12.8, 0.9, -0.3, 1, 0 }, { 4.2, 11.3, 1.5, -0.3, 1, 0 }, { 2.6, 9.7, 2.1, -0.3, 1, 0 },
		} else { { 2.5, 5.4, pz - 1.4, 0, 0.3, 1 }, { 2.4, 9.4, pz - 2.0, 0, 0, 1 }, { 1.3, 13.0, 3.2, 0, 1, 0.6 } } do
			table.insert(pk, { BRAMA * V3(X * z[1], z[2], z[3]), BRAMA:VectorToWorldSpace(V3(X * z[4], z[5], z[6])) })
			if z[2] == 14.2 and z[1] < 0 then zn[#pk] = "sSkrzyz" elseif z[2] == 6.2 then zn[#pk] = "sNurek" elseif z[1] == 5.8 then zn[#pk] = "sLira" end
		end
		T.S[nr] = szyna(pk, zn)
	end
end

---------------------------------------------------------------- gdzie jest głowa na szynie (w studach) i jak duży jest smok
function T.skala(t) -- po obronie maleją do dwóch małych smoczków
	local x = if GOL then 1 else 1 - 0.68 * gladko(PCHA + 0.42, PCHA + 0.98, t)
	return x
end
function T.glowa(nr, t)
	local r = T.S[nr]
	local op = (nr - 1) * 0.10 -- karmazynowy rusza chwilę później
	if t < T.OPLOT + 0.4 then
		local x = udzial(T.WSTAJE + op, T.STOJA + op, t)
		local s = mix(r.sZiemia - 2, r.sGora, 1 - (1 - x) ^ 2.2)
		s += 0.5 * sin(2.6 * t + nr) * gladko(T.STOJA, T.STOJA + 0.4, t) * (1 - gladko(2.5, 2.8, t))
		s -= 2.6 * gladko(2.45, 2.95, t) * (1 - gladko(U1 - 0.04, U1 + 0.10, t)) -- cofają się przed skokiem
		if t > U1 - 0.04 + 0.05 * (nr - 1) then
			local cel = T.naSpirali(r, T.gdzie(max(t, T.OPLOT)) - 5.6)
			s += (cel - r.sGora) * udzial(U1 - 0.04 + 0.05 * (nr - 1), T.OPLOT, t) ^ 1.25
		end
		if t < T.OPLOT then return s end
	end
	if t < KON then
		return T.naSpirali(r, T.gdzie(t) - mix(5.6, T.NIOSA, gladko(4.5, KON, t)))
	end
	local e = t - KON
	if t < PCHA then
		local z = zryw(t)
		local s = r.sPilka - 1.3 * exp(-5 * e) * abs(sin(9 * e)) - (0.55 + 0.35 * sin(3.1 * t + 2.2 * nr)) * gladko(0.3, 0.8, e) * (1 - z) + 0.35 * z
		if GOL then s -= 3.2 * gladko(PEK + 0.05, PCHA - 0.14, t) * (1 - udzial(PCHA - 0.13, PCHA, t) ^ 2) end -- zamach
		return s
	end
	e = t - PCHA
	if GOL then
		local TE = Czas.U2
		return klucze({ { PCHA, r.sPilka }, { PCHA + 0.10, r.sPilka + 2.6 }, { TE - 0.08, r.sSkrzyz }, { TE + 0.10, r.sNurek }, { TE + 0.42, mix(r.sNurek, r.sLira, 0.52) }, { TE + 0.86, r.sLira - 2.0 }, { TE + 1.25, r.sLira }, { 16, r.sLira } }, t, 2) + 0.45 * sin(2.7 * t + 1.5 * nr) * gladko(TE + 1.2, TE + 1.6, t)
	end
	return r.sPilka - 0.6 - 6.5 * wyjscie(udzial(0, 0.7, e), 2)
end
function T.naSpirali(r, q) -- miejsce na szynie, które leży obok punktu q toru piłki
	return mix(r.sSpirala, r.sPilka, (q - T.Q1) / (T.QK - T.Q1))
end

---------------------------------------------------------------- kotek: po kopnięciu wskakuje na splot i surfuje na grzbietach; po golu ląduje przed bramką, po obronie spada na murawę
function T.jedzie(t) return gladko(U1 + 0.20, U1 + 0.66, t) * (1 - gladko(T.ZEJSCIE, T.ZEJSCIE + 0.85, t)) end
function T.spadl() return T.PK0 - T.KK * 10.0 + T.KAM * 2.2 end -- (obrona) tu siedzi z dwoma smoczkami
function T.kotek(t) -- O, przód, prawo, jak bardzo jedzie
	local j = T.jedzie(t)
	if j <= 0 then return T.G, T.KI, T.NI, 0 end
	local tt = math.clamp(t, U1 + 0.2, KON)
	local za = 0.52 * T.SKOK -- tyle za głową splot jest najwyżej
	local q = min(T.gdzie(tt) - T.NIOSA - za * gladko(3.6, KON, tt), T.DR - T.NIOSA - za)
	q = max(q, -1.5)
	local e = t - KON
	local h = if e < 0 then 0.35 * sin(9 * t) else 0.14 * sin(3.1 * t) + 0.5 * exp(-5 * e) * sin(12 * e)
	local p = os(q) + Y * (T.promien(q) + 1.25 + h) + T.KK * (if e > 0 then 0.4 * zryw(t) else 0)
	local f = kier(q)
	e = t - PCHA
	if e > 0 then
		local x, cel, wys
		if GOL then
			x, wys = udzial(0.10, 0.98, e), 4.6
			cel = T.BRAMA * V3(T.BOK * 11.4, 0, 10.6) * POZIOM
		else
			x, wys = udzial(0.05, 0.62, e), 2.0
			cel = T.spadl()
		end
		local xx = x * x * (3 - 2 * x)
		p = p:Lerp(cel, xx) + Y * (wys * sin(pi * x))
		if not GOL then p += Y * (0.9 * sin(pi * udzial(0.62, 0.90, e))) end
		if GOL then f = f:Lerp(((T.BRAMA.ZVector * cos(T.PSI) + T.BRAMA.XVector * sin(T.PSI)) - T.BRAMA.XVector * (T.BOK * 0.75)).Unit, gladko(0.2, 0.9, e)) else f = f:Lerp((T.KK + T.KAM * 1.3).Unit, gladko(0.2, 0.9, e)) end
	end
	f = T.KI:Lerp((f * POZIOM).Unit, j)
	f = if f.Magnitude > 0.05 then f.Unit else T.NI
	return T.G:Lerp(p, j) + Y * (4 * j * (1 - j) * (if t > 6 then 2.4 else 2.2)), f, V3(-f.Z, 0, f.X), j
end
return T
