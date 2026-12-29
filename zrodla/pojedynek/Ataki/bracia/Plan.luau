--!native
-- RED THREAD, wspólny plan: chwile sceny i ruch obu braci. Czyta go strzał (Strzal.luau), kotek (Kot.luau) i zbliżenie oczu (Oczy.luau), dlatego własnych kopii tych liczb nikt nie robi.
-- Wszystko zależy tylko od t. Ten plik nie może wczytywać Uklad.luau (Uklad wczytuje Kot, a Kot wczytuje Plan).
--
-- P.ruch(kto, t) → { m, poza, oczy, buzia, stoi, sc }      kto: "rudy" (gracz) albo "czarny" (brat)
--   m: miednica jako CFrame w układzie kotka: −Z w stronę strzału, +X w prawo, środek układu to U.O (w finale po golu: Kot.SCENA)
--   poza: kąty w stopniach, stopy względem biodra w jednostkach modelu (opis przy POZY); oczy, buzia: nazwy z DaneKota.dodatki albo nil
--   stoi: { x, z, obrót, ile } stopy przyklejone do ziemi w tym miejscu, ile 0–1; sc = true: miejsce finału, nie strzału
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, udzial, mix, klucze, wyjscie = L.gladko, L.udzial, L.mix, L.klucze, L.wyjscie
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, rad, min, max, abs, sqrt = math.sin, math.cos, math.pi, math.rad, math.min, math.max, math.abs, math.sqrt
local GOL = Czas.GOL

local P = {
	KRZYK = 0.06, RZUT = 0.50, -- „RED!!”; szalik leci w ciemność
	NAPIETY = 1.04, -- staje w powietrzu: ktoś go trzyma
	OCZY = 1.14, -- w ciemności otwierają się oczy (gra pędzi tu 2,6 raza szybciej, więc do szarpnięcia mija tylko 0,3 s)
	SZARPIE = 1.98, -- brat ciągnie i wychodzi z ciemności
	MLOT = 2.04, LADUJE = 2.96, -- kotek leci na szaliku wokół brata
	PODBIJA = Czas.U1, -- 3,10: naciągnięty szalik podrzuca piłkę (pod zbliżeniem oczu)
	KRESKA = 3.00, OTWIERA = 3.07, MRUZY = 3.24, ZAMYKA = 3.44, ODSLANIA = 3.49, -- zbliżenie oczu (Oczy.luau): czerwona kreska przez ekran, kadr się otwiera, źrenice się zwężają, kadr zamyka się w kreskę, czerń odsłania skok
	SLOWO = 3.50, -- „THREAD!!”: słowo wbiega razem z nitką, bracia wiszą na tle księżyca
	KOP = 3.94, PUSZCZA = 4.00, -- obaj kopią naraz; piłka przez mgnienie stoi zgnieciona, potem rusza
	TNIE = 4.48, -- z kadru przed piłką na bramkę
	SPLOT = 4.93, -- dwa koty z nici zlewają się w jednego
	OWIJA = 11.18, KOKARDA = 11.62, -- (gol) nitka obiega bramkę, a dwa motki zawiązują z niej kokardę
	FINAL_OD = 11.45, PIATKA = 12.50, -- (gol) bracia zeskakują przed bramkę i przybijają piątkę
}
P.WYS = { rudy = 0.75 * 1.6, czarny = 0.75 * 1.6 * 1.12 } -- miednica w spoczynku
P.SKALA = { rudy = 1, czarny = 1.12 }
-- miejsca od U.O: x w prawo, z do tyłu (minus: w stronę bramki)
local KOTEK = V3(0, 0, 4.2) -- tu kotek woła
local BRAT = V3(-4.6, 0, -1.8) -- a tu, z lewej, jest ciemność
local BRAT2 = V3(-2.4, 0, -0.4) -- kręcąc kotkiem, brat podchodzi do piłki
local PILKA = V3(0.48, 0, 0)
P.BRAT, P.KOTEK = BRAT, KOTEK

---------------------------------------------------------------- pozy
-- tp pochylenie w przód, ty skręt barków w lewo, tr przechył; gp głowa w górę, gy głowa w lewo, gr przechył głowy
-- ręce (p prawa, l lewa): pp do przodu i w górę, pb w bok, pl łokieć, pw wydłużenie, ps przedramię do środka
-- stopy względem biodra (pf w przód, py w górę, px w bok od osi ciała; −0,57 to prosta noga), pk: palce w górę
-- uc uszy (do tyłu na minusie), og ogon w bok, ow ogon w górę
local POZY = {}
P.POZY = POZY
local STOI = { tp = 0, ty = 0, tr = 0, gp = 0, gy = 0, gr = 0, pp = 4, pb = 9, pl = 12, pw = 0, ps = 0, lp = 4, lb = 9, ll = 12, lw = 0, ls = 0, pf = 0, py = -0.57, px = 0, pk = 0, lf = 0, ly = -0.57, lx = 0, lk = 0, uc = 0, og = 0, ow = 0 }
local function poza(nazwa, w, baza)
	local p = table.clone(baza or STOI)
	for k, v in w do p[k] = v end
	POZY[nazwa] = p
	return p
end
POZY.STOI = STOI
poza("ZAMACH", { tp = -12, ty = -34, gp = 10, gy = 18, pp = 158, pb = 26, pl = 34, pw = 0.25, lp = 66, lb = 12, ll = 26, lw = 0.1, uc = -14 })
poza("RZUT", { tp = 24, ty = 30, gp = 4, gy = -18, pp = 92, pb = -4, pl = 4, pw = 0.45, lp = -34, lb = 34, ll = 30, uc = -10 })
poza("TRZYMA", { tp = -8, ty = 6, gp = 2, pp = 84, pb = -12, pl = 10, pw = 0.30, lp = 80, lb = -12, ll = 14, lw = 0.24, uc = 4 })
poza("SZARPNIETY", { tp = 30, gp = 20, pp = 104, pb = -8, pl = 0, pw = 0.6, lp = 104, lb = -8, ll = 0, lw = 0.6, pf = -0.36, py = -0.36, lf = -0.18, ly = -0.44, uc = -20, ow = 20 })
poza("MLOT", { tp = -4, gp = -18, pp = 60, pb = -10, pl = 0, pw = 0.5, lp = 60, lb = -10, ll = 0, lw = 0.5, pf = 0.34, py = -0.36, px = 0.08, pk = 40, lf = 0.16, ly = -0.46, lx = 0.10, lk = 30, uc = -24, ow = 40 }) -- odchylony do tyłu jak na karuzeli: głowy braci są daleko od siebie, a między łapami widać napięty szalik
poza("CIAGNIE", { tp = -20, gp = 6, pp = 56, pb = -14, pl = 40, pw = 0.1, lp = 56, lb = -14, ll = 40, lw = 0.1, uc = -8 }) -- zapiera się i ciągnie do siebie
poza("KRECI", { tp = -16, gp = 8, pp = 88, pb = -14, pl = 0, pw = 0.45, lp = 88, lb = -14, ll = 0, lw = 0.45, uc = -10 })
poza("NAPINA", { tp = 30, gp = 16, pp = 46, pb = 14, pl = 6, pw = 0.45, lp = 46, lb = 14, ll = 6, lw = 0.45, uc = -10 })
poza("PODRZUCA", { tp = -16, gp = 18, pp = 74, pb = 30, pl = 6, pw = 0.45, lp = 74, lb = 30, ll = 6, lw = 0.45, uc = 4 }) -- łapy na wysokości brzucha: szalik ani przez chwilę nie przechodzi przed buzią
-- kopnięcie prawą; drugi brat bierze lustro
poza("ZAMACH_NOGI", { tp = 22, ty = -26, gp = 10, gy = 14, pp = -50, pb = 40, pl = 20, lp = 96, lb = 30, ll = 10, lw = 0.2, pf = -0.46, py = -0.24, px = 0.02, pk = -40, lf = 0.12, ly = -0.50, lk = -30, uc = -18, ow = 24 })
poza("KOP", { tp = -30, ty = 30, gp = 26, gy = -12, pp = -46, pb = 66, pl = 8, pw = 0.2, lp = 70, lb = 70, ll = 8, lw = 0.3, pf = 0.55, py = 0.06, px = -0.10, pk = 20, lf = -0.26, ly = -0.44, lk = -50, uc = -16, ow = 34 })
poza("WYBICIE", { tp = 2, gp = 16, pp = -30, pb = 34, pl = 14, lp = 118, lb = 16, ll = 6, lw = 0.3, pf = -0.10, py = -0.40, pk = -30, lf = 0.22, ly = -0.30, lk = 10, uc = -16, ow = 34 }) -- leci w górę, jedna łapa wysoko
poza("PO_KOPIE", { tp = 14, ty = 10, gp = 8, pp = 60, pb = 30, pl = 20, lp = 40, lb = 40, ll = 20, pf = 0.30, py = -0.40, lf = -0.10, ly = -0.55, uc = 0 })
poza("PCHA", { tp = -18, ty = 0, gp = 10, pp = 86, pb = -10, pl = 18, pw = 0.4, lp = 86, lb = -10, ll = 18, lw = 0.4, uc = -16 })
-- finał po golu
poza("SPADA", { tp = 6, gp = 6, pp = 128, pb = 46, pl = 14, pw = 0.2, lp = 128, lb = 46, ll = 14, lw = 0.2, pf = 0.10, py = -0.36, lf = -0.10, ly = -0.30, uc = 14, ow = 40 })
poza("PRZYSIAD", { tp = 30, gp = 18, pp = -22, pb = 30, pl = 20, lp = -22, lb = 30, ll = 20, uc = -14, ow = 10 })
poza("ZERKA", { ty = 24, gy = 34, pp = 20, pb = 16, pl = 60, lp = 30, lb = 20, ll = 40, uc = 6, ow = 14 }) -- patrzy w lewo, na brata
poza("PIATKA_Z", { tp = -6, ty = -16, gy = 30, gp = 6, lp = -20, lb = 60, ll = 20, pp = 10, pb = 20, pl = 30, uc = 6, ow = 24 })
poza("PIATKA", { tp = -4, ty = 6, tr = 6, gy = 10, gp = 8, lp = 14, lb = 138, ll = 0, lw = 0.42, pp = 30, pb = 34, pl = 70, uc = 10, ow = 34 }) -- lewa łapa w bok i w górę: łapy spotykają się w szparze między głowami
poza("DUMNY", { tp = -10, gp = 10, gy = 10, pp = 150, pb = 26, pl = 26, pw = 0.3, lp = 40, lb = 36, ll = 70, ls = 40, uc = 8, ow = 30 })
-- po obronie
poza("TOCZY", { tp = 60, gp = -20, pp = 110, pb = 10, pl = 60, lp = 110, lb = 10, ll = 60, pf = 0.36, py = -0.22, lf = 0.36, ly = -0.22, uc = -10 })
poza("SIADL", { tp = 6, gp = -4, pp = 24, pb = 22, pl = 20, lp = 24, lb = 22, ll = 20, pf = 0.50, py = -0.10, px = 0.10, pk = 50, lf = 0.50, ly = -0.10, lx = 0.10, lk = 50, uc = -12, og = 10 })
local PARY = { { "pp", "lp" }, { "pb", "lb" }, { "pl", "ll" }, { "pw", "lw" }, { "ps", "ls" }, { "pf", "lf" }, { "py", "ly" }, { "px", "lx" }, { "pk", "lk" } }
local function lustro(p) -- ta sama poza drugą stroną ciała
	local w = table.clone(p)
	for _, n in PARY do w[n[1]], w[n[2]] = p[n[2]], p[n[1]] end
	for _, n in { "ty", "tr", "gy", "gr", "og" } do w[n] = -p[n] end
	return w
end
for n, p in table.clone(POZY) do POZY[n .. "_L"] = lustro(p) end
local function miedzy(a, b, x)
	local w = {}
	for n, v in a do w[n] = v + (b[n] - v) * x end
	return w
end
P.miedzy = miedzy
local function miekko(x) return x * x * (3 - 2 * x) end
local function ostro(x) return 1 - (1 - x) ^ 3 end -- od razu rusza, miękko staje
local function rozped(x) return x * x end
-- klucze póz: { czas, nazwa, krzywa dojścia }
local function zTabeli(tab, t)
	local i = #tab
	while i > 1 and tab[i][1] > t do i -= 1 end
	local a, b = tab[i], tab[i + 1]
	if not b or t <= a[1] then return POZY[a[2]] end
	return miedzy(POZY[a[2]], POZY[b[2]], (b[3] or miekko)(udzial(a[1], b[1], t)))
end
local function nazwa(tab, t) -- skokowo: miny
	local w
	for _, k in tab do if t >= k[1] then w = k[2] end end
	return if w == "" then nil else w
end

local R = { rudy = {}, czarny = {} }
R.rudy.POZY = {
	{ 0.00, "STOI" }, { 0.08, "STOI" }, { 0.36, "ZAMACH", ostro }, { 0.50, "ZAMACH" }, { 0.64, "RZUT", rozped }, { 0.86, "RZUT" }, { 1.02, "TRZYMA" }, { 1.94, "TRZYMA" }, { 2.08, "SZARPNIETY", ostro }, { 2.32, "MLOT" }, { 2.80, "MLOT" },
	{ 2.98, "NAPINA_L" }, { 3.18, "NAPINA_L" }, { 3.30, "PODRZUCA_L", ostro }, { 3.46, "WYBICIE_L" }, { 3.72, "ZAMACH_NOGI_L" }, { 3.83, "ZAMACH_NOGI_L" }, { P.KOP, "KOP_L", rozped }, { 4.14, "KOP_L" }, { 4.44, "PO_KOPIE_L" }, { 4.7, "PCHA" }, { 10.4, "PCHA" },
}
R.czarny.POZY = {
	{ 0.00, "TRZYMA" }, { 1.90, "TRZYMA" }, { 2.10, "CIAGNIE", ostro }, { 2.26, "KRECI" }, { 2.80, "KRECI" }, { 2.98, "NAPINA" }, { 3.18, "NAPINA" }, { 3.30, "PODRZUCA", ostro }, { 3.46, "WYBICIE" }, { 3.72, "ZAMACH_NOGI" }, { 3.83, "ZAMACH_NOGI" }, { P.KOP, "KOP", rozped }, { 4.14, "KOP" }, { 4.44, "PO_KOPIE" }, { 4.7, "PCHA" }, { 10.4, "PCHA" },
}
R.rudy.OCZY = { { 0, "" }, { 0.08, "Zacisk" }, { 0.84, "" }, { 1.98, "Zacisk" }, { 2.20, "Smiale" }, { P.KOP - 0.10, "Zacisk" }, { 4.20, "Smiale" } }
R.rudy.BUZIA = { { 0, "" }, { 0.08, "Krzyk" }, { 0.90, "" }, { 1.98, "Krzyk" }, { 2.92, "" }, { P.SLOWO, "Krzyk" }, { 4.3, "" } }
R.czarny.OCZY = { { 0, "brak" }, { P.OCZY, "Zmruz" }, { P.OCZY + 0.16, "Lod" }, { P.SZARPIE, "Zmruz" }, { 3.30, "Lod" }, { P.KOP - 0.10, "Zmruz" } }
R.czarny.BUZIA = { { 0, "" }, { P.SLOWO, "Krzyk" }, { 4.3, "" } }

---------------------------------------------------------------- droga miednicy: { czas, x, z, wysokość nad spoczynkiem, obrót w prawo }
local LEWY, PRAWY = V3(-2.20, 0, 1.45), V3(3.10, 0, 1.45) -- skąd skaczą: czarny z lewej strony piłki, rudy z prawej
local LEWY2, PRAWY2 = V3(-1.60, 0, 0.92), V3(2.50, 0, 0.92) -- a tu wiszą, kiedy kopią: nogi schodzą się na piłce, głowy odchylają się na boki
P.LEWY, P.PRAWY = LEWY, PRAWY
-- MŁOT: kotek na końcu szalika okrąża brata. Kąt od kierunku strzału w prawo, promień i wysokość.
local function brat(t) return BRAT:Lerp(BRAT2, gladko(2.16, 2.86, t)) end
P.brat = brat
local d0, d1 = KOTEK - BRAT, PRAWY - BRAT2
local KAT0, KAT1 = math.deg(math.atan2(d0.X, -d0.Z)), math.deg(math.atan2(d1.X, -d1.Z)) + 360
-- gra zwalnia tu z 2,6 do 1,0, więc klucze są nierówne po to, żeby w grze kotek krążył równo
local OBIEG = { { P.MLOT, 0 }, { 2.15, 0.025 }, { 2.30, 0.13 }, { 2.45, 0.31 }, { 2.55, 0.46 }, { 2.65, 0.64 }, { 2.75, 0.81 }, { 2.86, 0.95 }, { P.LADUJE, 1 }, { 3.2, 1 } }
local PROMIEN = { { P.MLOT, d0.Magnitude }, { 2.18, d0.Magnitude - 0.8 }, { 2.40, 5.7 }, { 2.54, 5.3 }, { 2.68, 5.8 }, { 2.82, 5.6 }, { P.LADUJE, d1.Magnitude }, { 3.2, d1.Magnitude } }
local WZLOT = { { P.MLOT, 0 }, { 2.28, 1.10 }, { 2.50, 1.80 }, { 2.70, 1.40 }, { 2.86, 0.50 }, { P.LADUJE, 0 }, { 3.2, 0 } }
function P.mlot(t) -- → miejsce kotka, kąt (stopnie)
	local u = klucze(OBIEG, t, 2)
	local a = mix(KAT0, KAT1, u)
	local r = klucze(PROMIEN, t, 2)
	return brat(t) + V3(sin(rad(a)) * r, max(0, klucze(WZLOT, t, 2)), -cos(rad(a)) * r), a, u
end
P.WYSOKO = 3.70 -- jak wysoko wiszą nad ziemią, gdy kopią
local SKOK = { { 3.20, 0 }, { 3.28, 0.25 }, { 3.46, 2.30 }, { 3.62, 3.30 }, { 3.80, 3.66 }, { P.KOP, P.WYSOKO }, { 4.02, 3.62 }, { 4.22, 2.40 }, { 4.44, 0 }, { 5, 0 } }

local function stoj(kto, x, z, h, obrot, pochyl, przechyl) return CF(x, P.WYS[kto] + h, z) * KAT(0, rad(-obrot), 0) * KAT(rad(-(pochyl or 0)), 0, rad(przechyl or 0)) end
local function przyPilce(kto, t) -- od lądowania po młocie: przysiad, skok i kopnięcie; druga wartość: ile stopy trzymają się ziemi
	local ku = if kto == "rudy" then 1 else -1
	local a, b = if ku > 0 then PRAWY else LEWY, if ku > 0 then PRAWY2 else LEWY2
	local p = a:Lerp(b, gladko(3.22, 3.74, t))
	local kuca = gladko(2.90, 3.02, t) * (1 - gladko(3.18, 3.28, t))
	local wisi = gladko(3.40, 3.74, t) * (1 - gladko(4.10, 4.40, t))
	return stoj(kto, p.X, p.Z, klucze(SKOK, t, 2) - 0.33 * kuca, -26 * ku, 0, -20 * ku * wisi), { p.X, p.Z, -26 * ku, 1 - gladko(3.22, 3.28, t) * (1 - gladko(4.36, 4.44, t)) }
end
local function przed(kto, t) -- do końca siłowania; obie wersje takie same
	local s, w = R[kto], {}
	w.poza, w.oczy, w.buzia = zTabeli(s.POZY, t), nazwa(s.OCZY, t), nazwa(s.BUZIA, t)
	local staje, stopy = przyPilce(kto, t)
	if kto == "rudy" then
		if t < P.MLOT then
			local n = 0.35 * gladko(P.NAPIETY - 0.02, P.NAPIETY + 0.06, t) -- szalik szarpnął go o pół kroku
			local ob = mix(-6, KAT0 - 180, gladko(0.1, 0.9, t))
			w.m = stoj(kto, KOTEK.X - 0.4 * n, KOTEK.Z - n, -0.10 * gladko(0.2, 0.4, t) - 0.10 * gladko(1.5, 1.9, t), ob)
			w.stoi = { KOTEK.X, KOTEK.Z - 0.3 * n, ob, 1 }
		else
			local p, a = P.mlot(t)
			local wisi = gladko(P.MLOT + 0.04, 2.34, t) * (1 - gladko(2.76, 2.94, t)) -- pęd odchyla go na zewnątrz kręgu
			local cel = CF(p + V3(0, P.WYS.rudy, 0)) * KAT(0, rad(180 - a), 0) -- przodem do brata
			local leci = cel * KAT(rad(38 * wisi), 0, rad(-14 * wisi))
			local x = gladko(P.LADUJE - 0.10, P.LADUJE + 0.06, t)
			w.m, w.stoi = leci:Lerp(staje, x), stopy
			stopy[4] *= x
		end
	else
		local _, a = P.mlot(max(t, P.MLOT))
		local krok = gladko(P.SZARPIE, 2.24, t)
		local n = 0.30 * gladko(P.SZARPIE, 2.14, t) * (1 - gladko(2.20, 2.40, t))
		local odchyl = 13 * gladko(2.2, 2.42, t) * (1 - gladko(2.70, 2.90, t)) -- przeciwwaga
		local B = brat(t)
		local kreci = CF(B + V3(0, P.WYS.czarny - 0.06 * krok, 0)) * KAT(0, rad(-a), 0) * CF(0, 0, n) * KAT(rad(odchyl), 0, 0)
		local y = gladko(2.84, 3.02, t)
		w.m = kreci:Lerp(staje * CF(0, 0.5 * sin(pi * udzial(2.84, 3.02, t)), 0), y)
		if y > 0.5 then
			w.stoi = stopy
			stopy[4] *= gladko(2.97, 3.03, t)
		else
			w.stoi = { B.X, B.Z, a, 1 - gladko(2.80, 2.88, t) }
		end
	end
	return w
end

---------------------------------------------------------------- finał: miejsce, przód i prawo podaje Strzal.ujecie (Kot.SCENA), przodem do kamery
local FIN = {
	-- przodem do kamery: rudy stoi w kadrze z prawej, więc brata ma po swojej prawej stronie i przybija prawą łapą (poza „_L”), a czarny lewą
	rudy = { x = -1.62, dal = -0.62, POZY = { { 0, "SPADA" }, { 11.90, "SPADA" }, { 12.00, "PRZYSIAD", ostro }, { 12.18, "ZERKA_L" }, { 12.34, "PIATKA_Z_L" }, { P.PIATKA, "PIATKA_L", rozped }, { 12.90, "PIATKA_L" }, { 13.20, "DUMNY" }, { 99, "DUMNY" } } },
	czarny = { x = 1.82, dal = 0.62, POZY = { { 0, "SPADA" }, { 11.98, "SPADA" }, { 12.08, "PRZYSIAD", ostro }, { 12.24, "ZERKA" }, { 12.38, "PIATKA_Z" }, { P.PIATKA, "PIATKA", rozped }, { 12.90, "PIATKA" }, { 13.20, "DUMNY_L" }, { 99, "DUMNY_L" } } },
}
local function lot(t, od) -- zeskok z góry
	local x = udzial(P.FINAL_OD, od, t)
	return 11 * (1 - x) ^ 1.0 * (1 + 0.9 * x)
end
local function poGolu(kto, t)
	local f = FIN[kto]
	local dotyk = if kto == "rudy" then 11.92 else 12.00
	local h = lot(t, dotyk) - 0.42 * gladko(dotyk - 0.01, dotyk + 0.07, t) * (1 - gladko(dotyk + 0.10, dotyk + 0.26, t)) + 0.50 * 4 * udzial(12.28, 12.70, t) * (1 - udzial(12.28, 12.70, t))
	local ku = if kto == "rudy" then 1 else -1
	local x = f.x + f.dal * gladko(12.20, 12.44, t) * (1 - gladko(12.90, 13.20, t)) -- na piątkę odskakują od siebie, żeby było widać łapy
	local ob = 16 * ku * gladko(12.08, 12.3, t) * (1 - gladko(12.86, 13.15, t)) - 6 * ku
	return {
		m = stoj(kto, x, 0, h, -ob), poza = zTabeli(f.POZY, t),
		oczy = if t > 12.42 then "Luki" elseif kto == "czarny" then (if t > 12.1 then "Lod" else "Zmruz") else "Smiale", buzia = if t > 12.1 then "Smiech" else nil,
		stoi = { x, 0, -ob, gladko(dotyk - 0.02, dotyk + 0.01, t) * (1 - gladko(12.20, 12.26, t) * (1 - gladko(12.60, 12.66, t))) }, sc = true, szal = true,
	}
end
-- obrona: kot z nici zwinął się w kłębek; bracia wtaczają się z lewej i klapią po jego bokach, oszołomieni
local STAJE, MR = 12.00, 1.62 -- kiedy motek staje i jaki ma promień
P.STAJE, P.MR = STAJE, MR
local function toczy(t) -- ile studów zostało do końca drogi
	local x = udzial(P.FINAL_OD, STAJE, t)
	return 13 * (1 - x) ^ 1.25
end
function P.motek(t) -- → gdzie staje (układ finału), obrót; skąd się bierze i jak spada, mówi Strzal.luau
	local e = max(0, t - STAJE)
	local buja = 0.16 * math.exp(-5 * e) * sin(15 * e) -- staje i jeszcze się buja
	return V3(-0.3 * buja, MR, 0.5), buja
end
local function poObronie(kto, t)
	local ku = if kto == "rudy" then -1 else 1 -- rudy z prawej strony kadru, czarny z lewej
	local op = if kto == "rudy" then 0.05 else 0.13
	local siada = STAJE + op
	local x = udzial(P.FINAL_OD, siada, t)
	local lezy = 1 - gladko(siada - 0.14, siada + 0.02, t)
	local e = max(0, t - siada)
	local h = mix(-0.66, 0.9 + 1.1 * abs(sin(pi * x * 2.5 + ku)), lezy) + 0.30 * math.exp(-7 * e) * abs(sin(16 * e)) * (1 - lezy)
	return {
		m = stoj(kto, 2.45 * ku + toczy(t - op) * 0.98, -0.2, h, -12 * ku, -6 * (1 - lezy), 9 * ku * (1 - lezy) + 3 * sin(9 * e) * math.exp(-2.5 * e)) * KAT(0, 0, rad(-400 * (1 - x) ^ 1.2 * lezy)),
		poza = miedzy(POZY.TOCZY, POZY.SIADL, 1 - lezy),
		oczy = if t < siada + 0.30 then "Zacisk" elseif kto == "czarny" then "Lod" else nil, buzia = if t < siada + 0.12 then "Krzyk" else nil, stoi = nil, sc = true, szal = true,
	}
end
local OD, DO = P.FINAL_OD, 14.70 -- od kiedy do kiedy stoją przy bramce (Kot.SCENA); potem gra wraca na boisko
P.DO = DO
function P.ruch(kto, t)
	if t > OD and t < DO then return (if GOL then poGolu else poObronie)(kto, t) end
	if t >= DO then -- z powrotem u siebie, poza kadrem
		return { m = stoj(kto, if kto == "rudy" then 0 else -3.2, 0, 0, 0), poza = STOI, oczy = if kto == "rudy" then nil else "Lod", stoi = nil, szal = true }
	end
	return przed(kto, min(t, 10.4))
end
return P
