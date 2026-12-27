--!native
--!optimize 2
-- Phantom Parade: gdzie w danej chwili jest palankin, piłka i kotek. Wszystko liczy się od razu NA BOISKU i zależy tylko od t i miejsca strzału;
-- korzystają z tego Strzal.luau (rysuje paradę, prowadzi piłkę i kamerę) i Kot.luau (jedzie na pomoście palankinu).
-- Osobny plik, bo Uklad wymaga Kota, a Strzal wymaga Układu. Wymiary sceny i miejsce gracza podaje Strzal.luau, zanim cokolwiek się narysuje.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, wyjscie, sprezyscie, mix, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.klucze
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, max, min, exp, pi, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local T = {}
local GOL, U1, KON, PEK = Czas.GOL, Czas.U1, Czas.KON, Czas.PEK
local PCHA = if GOL then Czas.KR else Czas.SM
T.PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
T.WSTAJE, T.STOI = 2.10, 2.66 -- palankin wyskakuje spod murawy
T.ZLAP = U1 + 0.36 -- piłka wpada na poduszkę
T.RUSZA = T.ZLAP + 0.06
T.ZNIKA = if GOL then 14.2 else 13.62 -- palankin zapada się pod murawę
T.ZEJSCIE = T.ZNIKA - 0.24 -- kotek zeskakuje
T.KROKI = 6 -- tyle podskoków parady do bramki
local HB, OD = 4.25, 3.0 -- wysokość siedzenia, o tyle palankin zostaje za piłką w siłowaniu
local PION = 1.5 -- pomost kotka pod środkiem siedzenia
T.HB, T.OD = HB, OD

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
	-- z której strony toru stanie kamera w siłowaniu (ten sam wzór co w init.luau): po tej samej stoi w locie, a parada skręca tak, żeby było ją widać z boku
	local NB, XB = BRAMA.ZVector, BRAMA.XVector
	local fi = math.atan2(-k:Dot(XB), -k:Dot(NB))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6)
	T.PSI = psi
	local pat = -(NB * cos(psi) + XB * sin(psi)) -- dokąd patrzy kamera w siłowaniu
	T.SG = if pat:Cross(k).Y < 0 then 1 else -1 -- 1: kamera po prawej stronie toru, parada jedzie w prawo ekranu
	local d = math.clamp(1.24 - math.acos(math.clamp(pat:Dot(k), -1, 1)), 0, 0.80) * T.SG
	T.KK = (k * cos(d) + T.NI * sin(d)).Unit
	T.S0 = min(6.4, 0.36 * T.DR) -- tu palankin czeka na piłkę
	local dl = min(8, 0.42 * T.DR)
	T.P1, T.P2 = T.BP + k * (0.40 * T.DR), T.PK0 - T.KK * dl
	-- po golu parada odpływa na bok bramki, z którego przyszła, i wiwatuje przodem do kamery
	T.BOK = if T.KK:Dot(XB) > 0 then -1 else 1
end

---------------------------------------------------------------- droga parady po murawie; s = 0 pod piłką strzelca, DR pod piłką w obronie
function T.droga(s)
	local u = s / T.DR
	if u <= 0 then return T.BP + T.KI * s end
	if u >= 1 then return T.PK0 + T.KK * (s - T.DR) end
	local v = 1 - u
	return T.BP * (v * v * v) + T.P1 * (3 * v * v * u) + T.P2 * (3 * v * u * u) + T.PK0 * (u * u * u)
end
function T.kier(s) return (T.droga(s + 0.25) - T.droga(s - 0.25)).Unit end
local function zryw(t)
	local x = 0
	for _, s in T.PCHNIECIA do x = max(x, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return x
end
T.zryw = zryw
local JAZDA = { { T.RUSZA, 0 }, { T.RUSZA + 0.22, 0.055 }, { 4.05, 0.30 }, { 4.50, 0.64 }, { 4.80, 0.875 }, { KON, 1 } }
function T.gdzie(t) return mix(T.S0, T.DR - OD, klucze(JAZDA, t, 2)) end -- droga palankinu
function T.krok(t) -- rytm marszu: ile podskoków już było (rośnie coraz szybciej), a w siłowaniu równe „hej-ho”
	if t < T.RUSZA then return 0 end
	if t < KON then return T.KROKI * udzial(T.RUSZA, KON, t) ^ 1.3 end
	return T.KROKI + 1.6 * (t - KON)
end
function T.pal(t) -- środek siedzenia (przód −Z), skala
	local skala = sprezyscie(udzial(T.WSTAJE, T.WSTAJE + 0.42, t)) * (1 - gladko(T.ZNIKA, T.ZNIKA + 0.34, t))
	local s = T.gdzie(t)
	local kr = T.krok(t)
	if t <= KON then
		local u = udzial(T.RUSZA, KON, t)
		local k = T.kier(s)
		local wys = mix(HB, T.PK.Y, gladko(0.45, 1, u))
		wys += -5.2 * (1 - sprezyscie(udzial(T.WSTAJE, T.STOI, t))) -- wyskakuje zza murawy
		local e = t - T.ZLAP
		if e > 0 then wys -= 0.95 * sin(min(pi, 9 * e)) * exp(-2 * e) end -- ugina się pod piłką
		local h = if t > T.RUSZA then abs(sin(pi * kr)) else 0
		wys += h * mix(1.15, 0.75, u)
		local kol = if t > T.RUSZA then sin(pi * kr) * (1 - u ^ 6) else 0 -- raz w lewo, raz w prawo
		return CF(T.droga(s) + Y * wys) * CFrame.lookAlong(ZERO, k) * KAT(-0.10 * sin(pi * min(1, u * 1.1)) + 0.07 * cos(2 * pi * kr) * gladko(0, 0.1, u), 0, 0.085 * kol), skala, h
	end
	local e = t - KON
	local ce = CFrame.lookAlong(ZERO, T.KK)
	local cofa = 0.9 * exp(-5 * e) * abs(sin(9 * e))
	if t < PCHA then
		local z = zryw(t)
		cofa += 0.30 * gladko(0.3, 0.8, e) * (1 - z) + 0.05 * sin(33 * t)
		if GOL then cofa += 2.3 * gladko(PEK + 0.05, PCHA - 0.14, t) * (1 - udzial(PCHA - 0.13, PCHA, t) ^ 2) end -- zamach
		return CF(T.PK - T.KK * (OD + cofa) + Y * (0.22 * abs(sin(pi * kr)) * (1 - z))) * ce * KAT(-0.05 - 0.10 * z + 0.02 * sin(26 * t) + 0.16 * exp(-4 * e) * sin(9 * e), 0, 0.03 * sin(pi * kr)), skala, 0
	end
	e = t - PCHA
	if GOL then -- pchnięcie, a potem parada odpływa łukiem na bok i skacze z radości
		local od = CF(T.PK - T.KK * (OD - 1.3 * sin(pi * udzial(0, 0.24, e)))) * ce * KAT(-0.14 * (1 - gladko(0.1, 0.4, e)), 0, 0)
		local h = abs(sin(5.6 * (e - 0.95))) * gladko(0.9, 1.1, e)
		local kam = T.BRAMA.ZVector * cos(T.PSI) + T.BRAMA.XVector * sin(T.PSI)
		local do_ = CF(T.BRAMA * V3(T.BOK * 13.6, 0, 6.6) * POZIOM + Y * (HB - 0.35 + 1.25 * h)) * CFrame.lookAlong(ZERO, (kam - T.BRAMA.XVector * (T.BOK * 0.55)).Unit) * KAT(0, 0, 0.07 * sin(5.6 * (e - 0.95)) * gladko(0.9, 1.1, e))
		local x = gladko(0.12, 1.0, e)
		return od:Lerp(do_, x) + Y * (2.2 * sin(pi * x)), skala, h
	end
	-- obrona: odbity, spada na murawę, dwa razy podskakuje i zostaje przechylony
	local x = wyjscie(udzial(0, 0.75, e), 2)
	local spad = HB - 2.05
	local y = T.PK.Y - (T.PK.Y - HB + spad) * min(1, (e / 0.52) ^ 2)
	if e < 0.52 then y += 1.6 * sin(pi * udzial(0, 0.52, e)) end
	if e > 0.52 then y += 0.8 * sin(pi * udzial(0.52, 0.80, e)) + 0.25 * sin(pi * udzial(0.80, 0.98, e)) end
	local prz = 0.20 * gladko(0.05, 0.5, e) * (1 - 0.45 * gladko(0.75, 1.0, e))
	return CF(T.PK0 - T.KK * (OD + 6.4 * x) + Y * y) * ce * KAT(prz * 0.6, 0.35 * x * T.SG, prz * T.SG * 0.8), skala, 0
end
local ZSUW = KON - 0.17 -- palankin hamuje, a piłka zjeżdża na złoty język z przodu
function T.pilka(t) -- środek piłki na boisku od U1 do KON
	local p = T.pal(max(t, U1)).Position
	if t < T.ZLAP then
		local x = udzial(U1, T.ZLAP, t)
		return T.B:Lerp(p, x ^ 0.85) + Y * (0.7 * sin(pi * x))
	end
	return p:Lerp(T.PK, udzial(ZSUW, KON, t) ^ 2)
end

---------------------------------------------------------------- kotek: biegnie po murawie, wskakuje na pomost z tyłu i na końcu zeskakuje na swoje miejsce
function T.jedzie(t) return gladko(U1 + 0.20, U1 + 0.58, t) * (1 - gladko(T.ZEJSCIE, T.ZEJSCIE + 0.85, t)) end
function T.kotek(t) -- O, przód, prawo, jak bardzo jedzie
	local j = T.jedzie(t)
	if j <= 0 then return T.G, T.KI, T.NI, 0 end
	local cf = T.pal(math.clamp(t, U1 + 0.2, T.ZNIKA))
	local prz = if GOL then gladko(PCHA + 0.45, PCHA + 1.0, t) else 0 -- po golu przeskakuje nad dachem na złoty język z przodu, żeby było go widać
	local p = cf * V3(0, mix(-PION, -1.0, prz) + 5.5 * sin(pi * prz), mix(3.25, -3.4, prz))
	local f = T.KI:Lerp((cf.LookVector * POZIOM).Unit, j)
	f = if f.Magnitude > 0.05 then f.Unit else T.NI
	return T.G:Lerp(p, j) + Y * (4 * j * (1 - j) * (if t > 6 then 2.4 else 1.5)), f, V3(-f.Z, 0, f.X), j
end
return T
