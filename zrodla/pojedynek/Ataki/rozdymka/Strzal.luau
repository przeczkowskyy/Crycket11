--!native
--!optimize 2
-- STRZAŁ „PUFFERFISH PANIC” (Pearl): piłka tonie w kałuży i wyskakuje z niej jako mała, obrażona rozdymka. Każde dotknięcie to PUF i ryba robi się większa.
-- Ryba JEST piłką od wynurzenia do końca. Leci tyłem i zawsze patrzy na nas, więc to jej mina opowiada scenę, a na obronę i na bramkę napiera zadkiem.
-- Odbija się od murawy jak piłka plażowa, w siłowaniu wyskakują jej kolce, potem uchodzi z niej powietrze i kotek dmucha jej w rurkę. „Hik!” i PUUUF.
-- Gol: zatyka całą bramkę jak korek, siatka naciąga się na niej jak sweter, a potem lata po stadionie jak puszczony balon i siada kotkowi na głowie.
-- Obrona: jeden pazurek i pfffft; w łapach bramkarza ląduje malutka rybka, która pluje mu wodą w nos.
-- Chwile: Plan.luau. Ryba: Ryba.luau i modele/skille/rozdymka.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko liczy się od razu na boisku, więc z każdego miejsca wygląda tak samo.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Ryba = require(script.Parent.Ryba)
local P = require(script.Parent.Plan)
local Laguna = require(script.Parent.Laguna)
local DaneR, DaneZ = require(script.Parent.DaneRyby), require(script.Parent.DaneZadu)
local gladko, udzial, wyjscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM, JEDEN = Vector3.yAxis, Vector3.zero, V3(1, 0, 1), Vector3.one
local TAU = 2 * pi
-- 1 biała piana, 2 jasny błękit, 3 turkus, 4 morski, 5 koral, 6 żółty
local TONY = { RGB(255, 255, 255), RGB(178, 242, 246), RGB(74, 206, 222), RGB(22, 146, 178), RGB(255, 122, 92), RGB(255, 214, 72) }
local WODA, PIANA = { 1, 2, 3, 2, 4 }, { 1, 1, 2 }
local M = {}
M.__index = M
local GOL, U1, KON, WRACA = Czas.GOL, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili ryba siłuje się z obroną
local TE = if GOL then Czas.U2 else 99 -- korek w bramce
local LAP = if GOL then 99 else Czas.LAP
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local WYS, GL = Ryba.WYS, Ryba.GL
local KONIEC_R = if GOL then P.WSKAKUJE else P.PILKA -- do tej chwili piłka jest rybą
local function poziom(v, inaczej)
	v *= POZIOM
	return if v.Magnitude > 1e-3 then v.Unit else inaczej
end
local function stoi(p, k) return CFrame.fromMatrix(p, k:Cross(Y).Unit, k) end -- krąg w płaszczyźnie prostopadłej do k
local function chwila(a, b, t, wej, wyj) return gladko(a - (wej or 0.05), a, t) * (1 - gladko(b, b + (wyj or 0.05), t)) end -- 0 → 1 → 0

---------------------------------------------------------------- wielkość ryby: każde PUF przestrzeliwuje i sprężynuje
local PUFY = { { P.SZTURCH1 + 0.02, 1.0, 1.32, 1 }, { P.SZTURCH2 + 0.02, 1.32, 1.65, 1 } } -- { chwila, z ilu, do ilu, jak długo sprężynuje }
do
	local r = 1.65
	for i, s in P.ODBICIA do
		local n = ({ 2.3, 3.0, 3.8 })[i]
		table.insert(PUFY, { s, r, n, 1 })
		r = n
	end
	for i, s in P.PUFY do -- siłowanie gra w grze prawie trzy razy szybciej, więc odbicia są dłuższe
		local n = ({ 4.5, 5.2, 6.0 })[i]
		table.insert(PUFY, { s, r, n, 1.9 })
		r = n
	end
	r = 1.35
	for i, s in P.DMUCHA do
		local n = ({ 2.1, 3.1, 4.2 })[i]
		table.insert(PUFY, { s + 0.03, r, n, 0.9 })
		r = n
	end
	table.insert(PUFY, { P.ODPYCHA, 4.2, 6.4, 1.1 })
end
local MOC_PUF = 0
local PROM = { { 0, 0.92 }, { P.WYNURZA, 0.92 }, { P.WYNURZA + 0.1, 1.0 } }
for _, q in PUFY do
	local s, a, b, d = q[1], q[2], q[3], q[4]
	for _, w in { { s - 0.05 * d, a }, { s, a * 0.93 }, { s + 0.05 * d, b * 1.15 }, { s + 0.11 * d, b * 0.95 }, { s + 0.17 * d, b * 1.03 }, { s + 0.24 * d, b } } do table.insert(PROM, w) end
	if q[1] == P.PUFY[3] then for _, w in { { P.PUSZCZA, 6.0 }, { P.PUSZCZA + 0.06, 6.15 }, { P.PUSZCZA + 0.30, 4.1 }, { P.PUSZCZA + 0.52, 2.2 }, { P.MALA, 1.30 }, { P.MALA + 0.08, 1.38 }, { P.MALA + 0.16, 1.35 } } do table.insert(PROM, w) end end
end
for _, w in { { P.WCIAGA, 6.4 }, { P.CISZA - 0.06, 7.1 }, { P.CISZA, 7.0 }, { P.HIK - 0.01, 7.0 }, { P.HIK + 0.03, 7.4 }, { P.HIK + 0.08, 6.9 }, { P.PUUUF, 7.0 } } do table.insert(PROM, w) end
for _, w in if GOL then { { 11.00, 7.6 }, { 11.06, 8.0 }, { 11.12, 7.6 }, { 11.17, 7.7 }, { TE - 0.03, 4.6 }, { TE + 0.05, 3.90 }, { TE + 0.13, 4.18 }, { TE + 0.22, 4.05 }, { P.SPUSZCZA - 0.10, 4.05 }, { P.SPUSZCZA, 4.35 }, { P.SPUSZCZA + 0.10, 3.4 }, { P.SPUSZCZA + 0.24, 2.0 }, { P.SPUSZCZA + 0.50, 1.35 }, { P.NA_GLOWIE, 1.25 }, { 16, 1.25 } }
	else { { P.PAZUREK - 0.01, 7.6 }, { P.PAZUREK + 0.05, 6.6 }, { P.PAZUREK + 0.16, 4.6 }, { P.PAZUREK + 0.30, 3.3 }, { P.PAZUREK + 0.45, 2.3 }, { P.PAZUREK + 0.58, 1.5 }, { LAP - 0.04, 1.15 }, { LAP + 0.05, 1.28 }, { LAP + 0.12, 1.12 }, { LAP + 0.2, 1.18 }, { 16, 1.18 } } do table.insert(PROM, w) end
table.sort(PROM, function(a, b) return a[1] < b[1] end)
for i = #PROM, 2, -1 do if PROM[i][1] - PROM[i - 1][1] < 1e-4 then table.remove(PROM, i) end end
local function promien(t) return klucze(PROM, t, 2) end
-- w siłowaniu rośnie głównie wszerz: na boki wystaje poza słupki, a nad nią dalej widać obronę
local SZER = { { KON, 1 }, { P.PUFY[1], 1 }, { P.PUFY[1] + 0.1, 1.08 }, { P.PUFY[2], 1.08 }, { P.PUFY[2] + 0.1, 1.18 }, { P.PUFY[3], 1.18 }, { P.PUFY[3] + 0.1, 1.34 }, { P.PUSZCZA + 0.06, 1.34 }, { P.PUSZCZA + 0.5, 1 }, { P.ODPYCHA, 1 }, { P.ODPYCHA + 0.08, 1.30 }, { PCHA, 1.34 }, { PCHA + 0.14, if GOL then 1.2 else 1.1 }, { PCHA + 0.4, 1 } }
local WYSO = { { 0, 1 }, { P.PUFY[1], 1 }, { P.PUFY[3] + 0.1, 0.88 }, { P.PUSZCZA, 0.88 }, { P.PUSZCZA + 0.5, 1 }, { P.MALA, 0.86 }, { P.DMUCHA[1], 0.86 }, { P.DMUCHA[1] + 0.1, 1 }, { P.ODPYCHA, 1 }, { P.ODPYCHA + 0.1, 0.88 }, { PCHA, 0.90 }, { PCHA + 0.1, 1 } }
local function odPufu(t) -- ile sekund od ostatniego PUF i jak długo ono sprężynuje
	local e, d = 9, 1
	for _, q in PUFY do if t >= q[1] and t - q[1] < e then e, d = t - q[1], q[4] end end
	return e, d
end

---------------------------------------------------------------- tor piłki, policzony na boisku; do układu sceny wraca przez doSceny()
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) }
-- START: piłka przed kopnięciem (na ziemi), KIER: kierunek lotu, PRAWO: w prawo od lotu, DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, PRAWO, DROGA = B0 * POZIOM, F, U.R, PRZ.D
local KU, W_PRAWO = BZ, BX -- od obrony do kamery w siłowaniu i w prawo na ekranie
local LOT -- odbicia: { czas, ile studów w stronę bramki, wysokość środka, wysokość łuku do następnego }
local function tor(t)
	local i = 1
	while i < #LOT - 1 and t > LOT[i + 1][1] do i += 1 end
	local a, b = LOT[i], LOT[i + 1]
	local x = udzial(a[1], b[1], t)
	return START + KIER * mix(a[2], b[2], x) + Y * (mix(a[3], b[3], x) + 4 * a[4] * x * (1 - x))
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
-- przed kopnięciem: piłka chwieje się i tonie, ryba wyskakuje, siada w kałuży, a po każdym PUF jej środek jest wyżej
local PRZED = { { 0, 1.02 }, { P.KALUZA, 1.02 }, { P.KALUZA + 0.05, 0.94 }, { P.KALUZA + 0.10, 1.10 }, { P.PLUM - 0.04, 0.98 }, { P.PLUM + 0.09, -1.5 }, { P.PLUM + 0.14, -1.9 }, { P.WYNURZA - 0.08, -1.9 }, { P.WYNURZA, -0.3 }, { P.WYNURZA + 0.16, 3.9 }, { P.WYNURZA + 0.19, 4.0 }, { P.SIADA - 0.02, 1.0 }, { P.SIADA + 0.05, 0.62 }, { P.SIADA + 0.13, 1.05 }, { P.SIADA + 0.21, 0.90 },
	{ P.SZTURCH1, 0.90 }, { P.SZTURCH1 + 0.08, 1.45 }, { P.SZTURCH1 + 0.18, 1.19 }, { P.SZTURCH2, 1.19 }, { P.SZTURCH2 + 0.08, 1.80 }, { P.SZTURCH2 + 0.18, 1.49 }, { U1, 1.49 } }
-- LOT BALONU po golu: { czas, w poziomie kadru (−1 … 1), w pionie (−1 … 1), ile studów od kamery }
local KADR, POL = CFrame.identity, U.TG * 1.78 -- kamera po golu i połowa szerokości kadru na stud głębi
local NG = P.NA_GLOWIE
local BALON = { { P.SPUSZCZA + 0.14, 0.42, 0.52, 19 }, { P.SPUSZCZA + 0.27, 0.62, -0.18, 15 }, { P.SPUSZCZA + 0.40, 0.10, 0.50, 12 }, { P.SPUSZCZA + 0.50, 0.02, -0.06, 9 }, { P.SPUSZCZA + 0.60, 0.50, 0.42, 12 }, { P.SPUSZCZA + 0.68, 0.02, 0.62, 14 } }
local function przedKamera(p, ku, d, pol) -- { miejsce, przód, prawo } dla kotka przed kamerą, z lewej
	local praw = (-ku):Cross(Y)
	local przod = (ku + praw * 0.34).Unit
	return { p - ku * d - praw * (0.53 * min(pol, 0.80) * d), przod, przod:Cross(Y) }
end
local function scenaKonca()
	local ku = -(KADR.LookVector * POZIOM).Unit
	return przedKamera(KADR.Position * POZIOM, ku, 13.0, POL)
end
local function balon(t) -- na boisku
	local a, b = P.SPUSZCZA, P.NA_GLOWIE
	if t <= a then return T end
	local pocz = BRAMA * V3(HIT.X, 3.7, 2.2)
	local kon = scenaKonca()[1] + Y * 6.7
	if t >= b then return kon end
	local tab = { { a, T.X, T.Y, T.Z }, { a + 0.05, pocz.X, pocz.Y, pocz.Z } }
	for _, q in BALON do
		local p = KADR * V3(q[2] * POL * q[4], q[3] * U.TG * q[4], -q[4])
		table.insert(tab, { q[1], p.X, max(1.6, p.Y), p.Z })
	end
	table.insert(tab, { b, kon.X, kon.Y, kon.Z })
	return V3(klucze(tab, t, 2), klucze(tab, t, 3), klucze(tab, t, 4))
end
-- UCIECZKA po obronie: o ile ryba jest obok toru, który prowadzi obrona. Wielka pętla w prawo, górą i z powrotem, potem mała sprężynka tuż nad łapami.
local PETLA, PETLA2, W_LAPY = PCHA + 0.02, PCHA + 0.50, LAP - 0.03
local function obrotPetli(t) return TAU * (1 - (1 - udzial(PETLA, PETLA2, t)) ^ 1.25) end
local function petla(t)
	if t <= PETLA or t >= W_LAPY then return ZERO end
	local a, b = obrotPetli(t), udzial(PETLA2 - 0.04, W_LAPY, t)
	local c = TAU * b
	return W_PRAWO * (6.4 * sin(a) - 2.0 * sin(c)) + Y * (4.1 * (1 - cos(a)) + 1.4 * (1 - cos(c))) - KU * (1.0 * (1 - cos(a)))
end
local function bicie(t) -- 0–1: pchnięcie w siłowaniu
	local w = 0
	for _, s in P.PUFY do w = max(w, gladko(s - 0.04, s + 0.07, t) * (1 - gladko(s + 0.16, s + 0.5, t))) end
	for _, s in { P.DUMNA + 0.08, P.PUUUF } do w = max(w, gladko(s - 0.05, s + 0.05, t) * (1 - gladko(s + 0.10, s + 0.36, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, klucze(PRZED, t, 2), B0.Z)
	elseif t <= KON then
		return L.doSceny(tor(t), PRZ)
	elseif t <= PCHA then
		local s = gladko(KON, KON + 0.3, t) * (1 - gladko(PCHA - 0.2, PCHA - 0.05, t)) * (1 - chwila(P.CISZA, P.HIK, t))
		return PK + (BX * (0.045 * sin(t * 59)) + Y * (0.045 * sin(t * 51 + 1))) * s - BZ * (0.24 * bicie(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then
		local x = udzial(PCHA, TE, t)
		return (PK - BZ * (0.24 * bicie(PCHA) * (1 - x))):Lerp(T, x ^ 1.25) + Y * (0.7 * 4 * x * (1 - x))
	end
	if t <= P.WSKAKUJE then return L.doSceny(balon(t), PRZ) end
	if t < WRACA then
		local x = udzial(P.WSKAKUJE, WRACA, t)
		return L.doSceny(balon(P.WSKAKUJE), PRZ):Lerp(C, x) + Y * (4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 5.2, 26, 0, t - WRACA, 0.40)
end
-- piłkę widać tylko na początku i na końcu, więc kręci się tylko wtedy
local OBR = if GOL then { { 0, 0 }, { P.WSKAKUJE, 0 }, { WRACA + 0.1, 4 * pi }, { 16, 4 * pi } } else { { 0, 0 }, { Czas.RZUT, 0 }, { WRACA, 14 }, { 15.7, 6 * pi }, { 16, 6 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35 + 0.10 * sin(t * 40) * chwila(P.KALUZA + 0.02, P.PLUM - 0.02, t), 0.5, 0.2) end
M.WSTRZASY = { { P.WYNURZA, 0.14 }, { P.SIADA, 0.08 }, { P.SZTURCH1 + 0.02, 0.10 }, { P.SZTURCH2 + 0.02, 0.14 }, { U1, 0.16 }, { P.ODBICIA[1], 0.20 }, { P.ODBICIA[2], 0.30 }, { P.ODBICIA[3], 0.42 }, { KON, 0.46 }, { P.ODPYCHA, 0.22 }, { P.DUMNA + 0.08, 0.14 }, { P.HIK, 0.10 }, { P.PUUUF, 0.40 } }
for i, s in P.PUFY do table.insert(M.WSTRZASY, { s, 0.12 + 0.03 * i }) end
for _, w in if GOL then { { TE, 0.62 }, { P.KOT_LADUJE, 0.10 }, { P.SPUSZCZA + 0.50, 0.14 }, { NG, 0.12 } } else { { P.PAZUREK, 0.12 }, { P.USIADL, 0.08 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera: z boku nad kałużą, potem za rybą; od uderzenia zwykła kamera pojedynku, po golu szeroki kadr na bramkę
local KATY -- { czas, kąt od kierunku lotu w lewo (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za rybą jest cel }
local FINAL_KAT = 0.10
local STRONA = 1 -- 1: kamera stoi z lewej strony lotu; −1: z prawej, bo z lewej jest płot
local PO_OBRONIE -- { gdzie stoi kamera gry po obronie (na ziemi), kierunek od bramki do niej }
local KON_D, KON_H, KON_Y = 25, 5.6, 5.4 -- (gol) odległość od bramki, wysokość kamery i miejsca, na które patrzy
local function kier(k) return KIER * cos(rad(k)) - PRAWO * (STRONA * sin(rad(k))) end
local function wBoisku(p)
	local q = BRAMA:PointToObjectSpace(p)
	return abs(q.X) < 30.5 and q.Z < 100
end
local function bezpiecznie(G, k, d) -- najbliższy kąt, przy którym kamera nie wychodzi za ścianę
	for i = 0, 100, 4 do
		for z = 1, -1, -2 do
			local a = k + i * z
			if a > 40 and a < 178 and wBoisku(G + kier(a) * d) then return a end
		end
	end
	return 172
end
local function kadr(G, k, d, h, y, x0, pol)
	local dir = kier(k)
	local bok = (-dir):Cross(Y)
	G -= bok * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
local function ustawKoniec()
	local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
	local G = BRAMA * V3(0.4, 0, 0)
	return G + dir * KON_D + Y * KON_H, G + Y * KON_Y
end
-- Gdzie jest środek ryby w siłowaniu: opiera się zadkiem o obronę, więc im większa, tym bliżej nas; przy rurce odsuwa się trochę w prawo, żeby kotek zmieścił się w kadrze.
local PALMY = {} -- { miejsce, obrót, wysokość }: dwie za bramką i dwie w tle ujęcia przy kałuży
local ZWROT = 52 -- przy rurce ryba patrzy tyle stopni w lewo od kamery, ku kotkowi
local function dziob(R) return -0.2 + 0.30 * (R - 1.35) end -- (przy rurce) ile w prawo od środka jest jej dzióbek: ryba rośnie w prawo, a kotek ma miejsce z lewej
local BLIZEJ = 2.4 -- sflaczała zsuwa się obronie z łap na wodę, tyle studów ku kamerze
local function zsuw(t) return gladko(P.PUSZCZA + 0.25, P.MALA, t) * (1 - gladko(P.ODPYCHA - 0.02, P.ODPYCHA + 0.10, t)) end
local function przyObronie(t, p, R, w)
	local rur = chwila(P.KOT_WPADA + 0.1, P.ODPYCHA, t, 0.3, 0.1)
	local q = p + KU * (0.74 * GL * R * w) + W_PRAWO * ((dziob(R) + 0.94 * R * sin(rad(ZWROT))) * rur)
	local z = zsuw(t)
	local dno = WYS * klucze(WYSO, t, 2) * R + 0.05
	q += KU * (BLIZEJ * z) - W_PRAWO * (1.3 * z * (1 - rur))
	return V3(q.X, mix(mix(q.Y, max(q.Y, dno), w), dno, z), q.Z)
end
local function przyRurce(t) -- { miejsce kotka, przód, prawo }: stoi po lewej, bokiem do nas
	local R = klucze({ { P.MALA, 1.35 }, { P.DMUCHA[1], 1.35 }, { P.DMUCHA[1] + 0.12, 2.1 }, { P.DMUCHA[2], 2.1 }, { P.DMUCHA[2] + 0.12, 3.1 }, { P.DMUCHA[3], 3.1 }, { P.DMUCHA[3] + 0.12, 4.2 } }, t, 2) -- bez drżenia, które ma sama ryba
	local a = rad(ZWROT)
	local dz = PK + KU * (BLIZEJ + 0.74 * GL * R + 0.94 * R * cos(a)) + W_PRAWO * dziob(R) -- jej dzióbek
	local p = dz - W_PRAWO * (4.45 + 0.30 * (R - 1.35)) + KU * 0.3
	local przod = (W_PRAWO + KU * 0.85).Unit -- w połowie do kamery: widać oba nadęte policzki
	return { V3(p.X, 0, p.Z), przod, przod:Cross(Y) }
end
-- { czas, o ile studów dalej od bramki, o ile wyżej patrzy }
local ODJAZD = { { 5.3, 0, 0 }, { P.PUFY[1], 1.0, 0 }, { P.PUFY[2], 2.4, 0 }, { P.PUFY[3] + 0.1, 4.2, 0 }, { P.PUSZCZA, 4.4, 0 }, { P.MALA, 0.6, 0 }, { P.DMUCHA[1], 0.6, 0 }, { P.DMUCHA[3], 2.4, 0 }, { P.ODPYCHA + 0.12, 4.4, 0 }, { P.CISZA, 5.0, 0 }, { PCHA, 5.0, 0 } }
for _, w in if GOL then { { 11.02, 6.4, 1.4 }, { 11.3, 5.0, 0 }, { 11.6, 0, 0 } } else { { 11.08, 7.6, 3.4 }, { 11.14, 9.0, 5.6 }, { 11.22, 9.2, 5.6 }, { 11.33, 7.6, 4.0 }, { 11.50, 5.5, 2.0 }, { LAP + 0.05, 3.5, 0.3 }, { 12.3, 0, 0 } } do table.insert(ODJAZD, w) end
local PATRZY = nil -- dokąd patrzy kamera (ujecie idzie zawsze przed ustaw): palm poza kadrem w locie nie ma
function M.ujecie(t, cf, _, pol)
	POL = pol
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else (tor(min(t, KON)) - START):Dot(KIER)) - a[7])
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		-- po kopnięciu omija kotka łukiem, bo z niektórych miejsc przelatywała mu przed samym nosem
		local r = c2 - START + KIER * 2.7
		local b = 0.5 * (sqrt(max(0, 74 - r:Dot(KIER) ^ 2)) + STRONA * r:Dot(PRAWO)) -- ile brakuje do 8,6 kroku w bok od niego
		c2 -= PRAWO * (STRONA * (b + sqrt(b * b + 0.6)) * gladko(U1, 3.32, t))
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za ścianą
	end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	if c2 then
		local x = gladko(4.66, 5.30, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	do -- kamera cofa się razem z rosnącą rybą, a przy ucieczce powietrza zadziera głowę
		local od = klucze(ODJAZD, t, 2)
		if od > 0.01 or od < -0.01 then
			local dir = (cel - p).Unit
			p -= dir * od
			cel += Y * klucze(ODJAZD, t, 3)
			p += Y * (0.10 * od)
			-- przy najprostszej obronie kamera stoi bliżej i niżej: u największej ryby uciekały z kadru oczy
			local brak = max(0, 26.3 - (p - PK).Magnitude) * gladko(10.30, 10.62, t) * (1 - gladko(11.02, 11.30, t))
			p += Y * (0.30 * brak) - dir * brak
			cel += Y * (0.42 * brak)
		end
	end
	if t > P.KOT_WPADA - 0.1 and t < P.ODPYCHA + 0.4 then Kot.RURKA = przyRurce(t) end
	if GOL then
		local a, b = ustawKoniec()
		KADR = CFrame.lookAt(a, b)
		local x = gladko(PCHA + 0.10, TE + 0.30, t) * (1 - gladko(14.40, 15.1, t))
		p, cel = p:Lerp(a, x), cel:Lerp(b, x)
		if t > 11 then Kot.SCENA = przedKamera(p * POZIOM, ((p - cel) * POZIOM).Unit, 13.0, pol) end -- kotek ląduje z lewej, blisko kamery, przodem do niej
	elseif t > 11 then
		Kot.SCENA = przedKamera(PO_OBRONIE[1], PO_OBRONIE[2], 13.4, pol) -- po obronie kotka rzuca przed kamerę, z lewej, poza wszystko, co robi bramkarz
	end
	PATRZY = (cel - p).Unit
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, PRAWO = S * POZIOM, k, V3(-k.Z, 0, k.X)
	local e = (PK * POZIOM - START):Dot(k)
	DROGA = e
	local O = P.ODBICIA
	LOT = {
		{ U1, 0, 1.49, 2.1 }, { O[1], 0.28 * e, 0.60 * WYS * 1.65, 2.5 }, { O[2], 0.55 * e, 0.60 * WYS * 2.15, 2.5 }, { O[3], 0.80 * e, 0.60 * WYS * 2.75, 1.5 }, { KON, e, PK.Y, 0 }, { KON + 1, e, PK.Y, 0 },
	}
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a0, a1, a2, a25
	local KT = START - k * 1.6 -- między kotkiem a kałużą
	for _, st in { 1, -1 } do
		STRONA = st
		a0, a1, a2, a25 = bezpiecznie(KT, 74, 12), bezpiecznie(START, 78, 12), bezpiecznie(START, 84, 13), bezpiecznie(START + k, 108, 14)
		if min(a1, a2, a25) > 48 and max(a1, a2, a25) < 144 and abs(a0 - 74) < 40 then break end -- przy lewym płocie z boku nie ma miejsca: kamera przechodzi na prawą stronę
	end
	Kot.STRONA = STRONA
	local function x(lewa, prawa) return if STRONA > 0 then lewa else prawa end -- z prawej strony kotek stoi na lewo od ryby, a lewy bok ekranu zasłania plansza
	local a3, a4 = bezpiecznie(START + k * (e * 0.4), 160, 15), bezpiecznie(START + k * (e * 0.8), 168, 17)
	KATY = {
		{ 0.00, 166, 17.0, 7.4, 2.9, x(0.24, 0.30), 1.8 }, { 0.26, mix(166, a0, 0.5), 13.4, 6.4, 1.8, x(0.24, 0.32), 1.8 },
		{ P.WYNURZA - 0.02, a0, 11.6, 4.6, 2.1, x(0.26, 0.24), 1.6 }, { P.SIADA, a0, 11.6, 3.0, 2.6, x(0.31, 0.23), 1.6 }, { P.SZTURCH1 - 0.1, a1, 10.8, 2.6, 2.55, x(0.33, 0.22), 1.5 },
		{ P.SZTURCH2 + 0.06, a1, 11.0, 2.5, 2.65, x(0.35, 0.22), 1.6 }, { 2.62, a1, 11.4, 2.5, 2.75, x(0.35, 0.22), 1.7 }, { 2.88, mix(a2, a25, 0.35), 13.0, 3.2, 2.4, x(0.12, 0.28), 1.0 },
		{ 3.10, a25, 14.0, 3.4, 2.6, x(-0.06, 0.14), 0 }, { 3.32, mix(a25, a3, 0.5), 13.6, 3.4, 3.2, x(-0.18, -0.06), 0 }, { 3.62, mix(a25, a3, 0.9), 12.8, 3.4, 3.1, -0.22, 0 }, { 4.10, a4, 14.2, 3.8, 3.6, -0.22, 0 },
		{ 4.58, a4, 16.4, 4.2, 3.8, -0.14, 0 }, { 5.35, a4, 18.0, 5.4, 4.4, 0, 0 },
	}
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	KU = BZ * cos(psi) + BX * sin(psi)
	W_PRAWO = (-KU):Cross(Y)
	local bok = if (PRAWO * STRONA):Dot(BX) > 0 then 27.4 else -27.4
	local z0 = BRAMA:PointToObjectSpace(START).Z
	PALMY = { { BRAMA * V3(-14.5, 0, -4.4), 0.4, 10.5 }, { BRAMA * V3(15.5, 0, -4.8), 2.6, 9.6 }, { BRAMA * V3(bok, 0, z0 - 8), 1.0, 10 }, { BRAMA * V3(bok, 0, z0 + 6.5), 3.6, 11 } }
	PO_OBRONIE = { PK * POZIOM + KU * 16.5 - W_PRAWO * 1.5, KU }
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
	local a, b = ustawKoniec()
	KADR = CFrame.lookAt(a, b)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(PRZ.A * B0, k)
end

---------------------------------------------------------------- mina ryby
-- oko, zrs (źrenica), pow (powieka), kat (dodatni: gniew), wes (^ ^), us, pol (policzki); usta przełączają się od razu
local ZWYKLA = { oko = 0.40, zrs = 0.95, pow = 0, kat = 0, wes = 0, us = 1.1, pol = 0.3, px = 0.66, usta = "Dziobek" }
local OBRAZONA = { oko = 0.45, pow = 0.36, kat = 17, us = 1.25, pol = 0.15 }
local MINY = {
	{ 0, { usta = "Och", oko = 0.47, zrs = 0.60, us = 0.9 } }, { P.SIADA - 0.02, { usta = "Dziobek", oko = 0.45, pow = 1, kat = 0, us = 1.0 } }, { P.SIADA + 0.12, OBRAZONA },
	{ P.SZTURCH1 + 0.01, { usta = "Och", oko = 0.50, zrs = 0.55, us = 0.8, pol = 0.7 } }, { P.SZTURCH1 + 0.17, { oko = 0.45, pow = 0.44, kat = 22, us = 1.2, pol = 0.6 } },
	{ P.SZTURCH2 + 0.01, { usta = "Och", oko = 0.50, zrs = 0.50, us = 0.9, pol = 0.9 } }, { P.SZTURCH2 + 0.20, { oko = 0.44, pow = 0.50, kat = 25, us = 1.2, pol = 0.9 } },
	{ U1 - 0.05, { usta = "Och", oko = 0.52, zrs = 0.42, us = 1.35, pol = 0.2 } }, { P.ODBICIA[2] + 0.14, { usta = "Och", oko = 0.44, zrs = 0.44, us = 1.1, pol = 0.4 } }, { P.ODBICIA[3] + 0.14, { usta = "Och", oko = 0.42, zrs = 0.44, us = 1.15, pol = 0.4 } },
	{ KON, { oko = 0.38, pow = 1, kat = 26, us = 1.1, pol = 1 } }, { KON + 0.22, { oko = 0.39, pow = 0.34, kat = 22, us = 1.1, pol = 0.7 } },
}
for i, s in P.PUFY do
	table.insert(MINY, { s, { usta = "Och", oko = 0.42 + 0.01 * i, zrs = 0.55 - 0.05 * i, us = 0.8 + 0.1 * i, pol = 0.6 + 0.2 * i } })
	table.insert(MINY, { s + 0.34, if i < 3 then { oko = 0.39, pow = 0.30, kat = 20, us = 1.1, pol = 0.6 + 0.2 * i } else { oko = 0.42, zrs = 0.6, us = 0.8, pol = 1 } })
end
for _, w in {
	{ P.PUSZCZA, { usta = "Och", oko = 0.44, zrs = 0.5, us = 0.75, pol = 0.2 } }, { P.MALA, { oko = 0.47, zrs = 0.72, pow = 0.30, kat = -20, us = 1.0, pol = 0 } }, { P.WDECH, { oko = 0.50, zrs = 0.60, us = 1.1, pol = 0 } },
	{ P.DMUCHA[1], { oko = 0.48, zrs = 0.50, us = 1.0, pol = 0.8 } }, { P.DMUCHA[3], { oko = 0.45, zrs = 0.42, us = 0.95, pol = 1 } }, { P.ODPYCHA, { usta = "Och", oko = 0.44, zrs = 0.45, us = 0.9, pol = 1 } },
	{ P.DUMNA, { usta = "Smiech", oko = 0.40, pow = 0.34, kat = 20, us = 1.1, pol = 0.7 } }, { P.WCIAGA, { usta = "Och", oko = 0.40, zrs = 0.85, us = 1.25, pol = 0 } }, { P.CISZA - 0.04, { oko = 0.42, zrs = 0.62, us = 0.75, pol = 1.25 } },
	{ P.HIK, { usta = "Och", oko = 0.46, zrs = 0.36, us = 0.55, pol = 0.5 } }, { P.HIK + 0.09, { oko = 0.45, zrs = 0.34, us = 0.7, pol = 0.9 } }, { P.PUUUF, { usta = "Och", oko = 0.42, zrs = 0.38, us = 0.95, pol = 0.9 } },
} do table.insert(MINY, w) end
for _, w in if GOL then {
	{ TE - 0.02, { oko = 0.46, pow = 1, kat = 0, us = 1.15, pol = 0.9, px = 0.5 } }, { TE + 0.16, { usta = "Och", oko = 0.50, zrs = 0.42, us = 0.95, pol = 0.8, px = 0.5 } }, { TE + 0.62, { usta = "Smiech", oko = 0.50, zrs = 0.9, wes = 1, us = 1.25, pol = 0.9, px = 0.5 } },
	{ P.SPUSZCZA - 0.10, { usta = "Dziobek", oko = 0.50, zrs = 0.5, us = 1.1, pol = 1.2, px = 0.5 } }, { P.SPUSZCZA, { usta = "Och", oko = 0.48, zrs = 0.42, us = 1.1, pol = 0 } },
	{ NG, { oko = 0.46, pow = 1, kat = 0, us = 1.1, pol = 0.3 } }, { NG + 0.12, { oko = 0.46, zrs = 0.9, pow = 0.3, us = 1.1, pol = 0.3 } }, { P.BANKA, { oko = 0.46, wes = 1, us = 1.0, pol = 0.8 } }, { P.BANKA + 0.30, { usta = "Smiech", oko = 0.46, wes = 1, us = 1.3, pol = 0.5 } },
} else {
	{ P.PAZUREK, { usta = "Och", oko = 0.46, zrs = 0.36, us = 1.0, pol = 0 } }, { P.PAZUREK + 0.34, { usta = "Och", oko = 0.48, zrs = 0.5, us = 1.1, pol = 0 } }, { LAP - 0.02, { oko = 0.47, pow = 1, kat = 0, us = 1.0, pol = 0.2 } }, { LAP + 0.10, OBRAZONA },
	{ P.PLUJE - 0.10, { oko = 0.45, pow = 0.40, kat = 22, us = 0.8, pol = 1.3 } }, { P.PLUJE, { oko = 0.45, pow = 0.36, kat = 22, us = 1.4, pol = 0 } }, { P.PLUJE + 0.32, { usta = "Smiech", oko = 0.45, wes = 1, us = 1.3, pol = 0.5 } },
} do table.insert(MINY, w) end
for _, m in MINY do setmetatable(m[2], { __index = ZWYKLA }) end
local LICZBY = { "oko", "zrs", "pow", "kat", "wes", "us", "pol", "px" }
local function mina(t)
	local i = 1
	while i < #MINY and MINY[i + 1][1] <= t do i += 1 end
	local b = MINY[i]
	local a = MINY[max(1, i - 1)]
	local x = gladko(0, 0.07, t - b[1])
	local w = { usta = b[2].usta }
	for _, n in LICZBY do w[n] = mix(a[2][n], b[2][n], x) end
	return w
end
-- mruga co jakiś czas, gdy ma otwarte oczy
local MRUGA = { 1.44, 5.40, 6.05, 6.80, 8.62, 10.20 }
if GOL then for _, s in { 12.02 } do table.insert(MRUGA, s) end else for _, s in { 11.86, 12.7, 13.5 } do table.insert(MRUGA, s) end end
-- obrót względem kamery: czas, w lewo na ekranie, w górę, przechył (stopnie)
local ZWROTY = {
	{ 3.10, 0, 6, 0 }, { 3.30, 8, 10, 10 }, { P.ODBICIA[1], -4, 4, -6 }, { P.ODBICIA[1] + 0.2, -10, 10, -14 }, { P.ODBICIA[2], 4, 4, 6 }, { P.ODBICIA[2] + 0.22, 10, 10, 13 }, { P.ODBICIA[3], -3, 4, -4 }, { 4.80, -6, 8, -9 }, { KON, 0, 4, 0 },
	{ 5.62, 5, 4, 3 }, { 6.0, 0, 5, 0 }, { 6.38, -6, 4, -4 }, { 6.8, 0, 5, 0 }, { 7.12, 5, 4, 4 }, { P.PUSZCZA, 0, 5, 0 }, { P.PUSZCZA + 0.12, 16, 6, 7 }, { P.PUSZCZA + 0.26, -14, 6, -8 }, { P.PUSZCZA + 0.40, 18, 6, 8 }, { P.MALA, 8, 4, 0 }, { P.KOT_WPADA + 0.20, ZWROT, 2, 0 }, { P.DMUCHA[3] + 0.1, ZWROT, 2, 0 },
	{ P.ODPYCHA + 0.02, ZWROT - 6, 4, 0 }, { P.DUMNA + 0.06, 0, 7, 0 }, { P.WCIAGA, 0, 8, 0 }, { P.CISZA, 0, 5, 0 }, { P.HIK, 0, 5, 0 }, { P.HIK + 0.03, 0, 12, 0 }, { P.HIK + 0.09, 0, 5, 0 }, { P.PUUUF, 0, 4, 0 }, { 16, 0, 4, 0 },
}
local KOLCE = { { 3.6, 0 }, { P.ODBICIA[2], 0 }, { P.ODBICIA[2] + 0.12, 6 }, { P.ODBICIA[3], 6 }, { P.ODBICIA[3] + 0.12, 10 }, { P.PUFY[1], 10 }, { P.PUFY[1] + 0.3, 14 }, { P.PUFY[2], 14 }, { P.PUFY[2] + 0.3, 18 }, { P.PUFY[3], 18 }, { P.PUFY[3] + 0.3, 22 }, { P.PUSZCZA, 22 }, { P.PUSZCZA + 0.5, 0 },
	{ P.DMUCHA[2], 0 }, { P.DMUCHA[2] + 0.12, 6 }, { P.DMUCHA[3], 6 }, { P.DMUCHA[3] + 0.14, 13 }, { P.ODPYCHA, 13 }, { P.ODPYCHA + 0.14, 22 } }
for _, w in if GOL then { { P.SPUSZCZA, 22 }, { P.SPUSZCZA + 0.22, 0 } } else { { P.PAZUREK, 22 }, { P.PAZUREK + 0.34, 0 } } do table.insert(KOLCE, w) end

---------------------------------------------------------------- ryba
function M:_ryba(t, pb, kam)
	local r = self.ryba
	if t < P.WYNURZA - 0.03 or t >= KONIEC_R then
		r:schowaj()
		self.p, self.R, self.baza = pb, RP, pb
		Ryba.poloz(self.zad, nil, 0)
		return
	end
	local R, o = promien(t), mina(t)
	o.oko *= if GOL and t > 11.2 or t < 2.8 then 0.94 else 0.88
	local wielka = gladko(3.4, 6.2, R) * (if GOL then 1 - gladko(11.12, TE, t) else 1) -- u wielkiej ryby buzia zostaje mała i cała mieści się między planszami
	o.oko *= 1 - 0.34 * wielka
	o.us *= 1 - 0.26 * wielka
	o.flak = t > P.PUSZCZA + 0.46 and t < P.DMUCHA[2] - 0.02 -- sflaczała
	for _, s in MRUGA do o.pow = max(o.pow, if o.wes < 0.3 then chwila(s, s + 0.03, t, 0.04, 0.05) else 0) end
	local p, sx, sy, sz = pb, 1, 1, 1
	self.baza = pb
	-- sprężynuje po każdym PUF
	local e, d = odPufu(t)
	local g = 0.12 * exp(-9 * e / d) * sin(26 * e / d)
	sx, sy, sz = (1 + g) * klucze(SZER, t, 2), (1 - g) * klucze(WYSO, t, 2), 1 + 0.5 * g
	if t < KON then -- murawa ją spłaszcza
		local q = math.clamp(pb.Y / (WYS * R), 0.52, 1)
		sy *= q
		local b = 1 / sqrt(q)
		sx, sz = sx * b, sz * b
		if t < P.SIADA then local w = 0.16 * chwila(P.WYNURZA + 0.02, P.WYNURZA + 0.10, t); sy, sx, sz = sy + w, sx - 0.6 * w, sz - 0.6 * w end
	end
	e = t - KON -- plask o obronę: naleśnik, potem odbicie
	if e > -0.05 and e < 1 then
		local w = if e < 0 then gladko(-0.05, 0, e) else exp(-6.5 * e) * cos(21 * e)
		sz, sx, sy = sz * (1 - 0.40 * w), sx * (1 + 0.20 * w), sy * (1 + 0.14 * w)
	end
	if t > KON and t < PCHA then
		local b = bicie(t)
		sz, sx, sy = sz * (1 + 0.10 * b), sx * (1 - 0.03 * b), sy * (1 - 0.03 * b)
		local wc = chwila(P.CISZA - 0.06, P.PUUUF, t, 0.22, 0.05) -- nabrała powietrza: wyżej i węziej
		sy, sx = sy * (1 + 0.07 * wc), sx * (1 - 0.03 * wc)
		local dr = 0.02 * sin(t * 47) * chwila(P.PUSZCZA + 0.05, P.MALA, t)
		sx, sy = sx + dr, sy - dr
	end
	local w = gladko(4.55, KON, t)
	local kret, gora, prz = klucze(ZWROTY, t, 2), klucze(ZWROTY, t, 3), klucze(ZWROTY, t, 4)
	if GOL then w *= 1 - gladko(PCHA + 0.05, TE - 0.02, t) elseif t > PCHA then w *= 1 - gladko(PCHA + 0.05, LAP - 0.12, t) end
	p = przyObronie(t, p, R * sz, w)
	local ku = poziom(kam - p, BZ)
	local pl, plw, ogon = 26 * sin(t * 21), 0.50, 20 * sin(t * 13)
	if t < U1 then -- przed kopnięciem patrzy na kotka, ale tak, żeby było widać całą buzię
		kret = -30 * STRONA * (1 - gladko(2.80, U1, t))
		gora, plw = 8, 0.72
		if t < P.SIADA then prz = 26 * sin((t - P.WYNURZA) * 17) end
	end
	local rot = CFrame.lookAlong(ZERO, ku) * KAT(0, -rad(kret), 0) * KAT(rad(gora), 0, rad(prz))
	if t > PCHA - 0.3 and t < PCHA + 0.02 then p += V3(sin(t * 71), sin(t * 63), 0) * (0.05 * gladko(P.HIK + 0.05, PCHA, t)) end
	if GOL and t > PCHA then
		local x = gladko(11.08, TE - 0.02, t)
		-- KOREK: bramka spłaszcza ją od góry i rozpycha na boki
		local e2 = t - TE
		local dg = if e2 > 0 then 0.10 * exp(-6 * e2) * cos(24 * e2) else 0
		local k = x * (1 - gladko(P.SPUSZCZA, P.SPUSZCZA + 0.16, t))
		if t < P.SPUSZCZA then p = p:Lerp(BRAMA * V3(0, 3.70, -0.2 - 6 * dg), x) end
		sx, sy, sz = mix(sx, 1.90 * (1 + 0.3 * dg), k), mix(sy, 1 + 0.3 * dg, k), mix(sz, 1.26 * (1 - 1.6 * dg), k)
		if t < P.SPUSZCZA then rot = rot:Lerp(CFrame.lookAlong(ZERO, (BZ * 0.75 + ku * 0.25).Unit) * KAT(rad(2), 0, rad(1.5 * sin(5 * t))), x) end
		if t > P.SPUSZCZA then -- balon: powietrze ucieka dzióbkiem, więc leci zadkiem do przodu
			local v = (balon(min(NG, t + 0.02)) - balon(max(P.SPUSZCZA + 0.03, t - 0.02)))
			local f = (ku * 1.9 - (if v.Magnitude > 0.01 then v.Unit else ZERO)).Unit -- buzią dalej do nas
			local leci = 1 - gladko(NG - 0.10, NG, t)
			local q = t - P.SPUSZCZA
			p = balon(t)
			rot = CFrame.lookAlong(ZERO, (ku + (f - ku) * leci).Unit) * KAT(rad(6), 0, leci * (9 * q + 0.7 * sin(30 * q)))
			local dl = 0.20 * leci * gladko(0.05, 0.2, q)
			sx, sy, sz = sx * (1 - 0.4 * dl), sy * (1 - 0.4 * dl), sz * (1 + dl)
			pl, plw = 40 * sin(t * 60), 0.62
			if t > NG - 0.10 and self.sc.kot.czubek then -- siada na głowie: dokładnie tam, gdzie jest maska
				local h = t - NG
				local ug = if h > 0 then 0.30 * exp(-9 * h) * cos(26 * h) else 0
				sy, sx, sz = sy * (1 - ug), sx * (1 + 0.5 * ug), sz * (1 + 0.5 * ug)
				p = p:Lerp(self.sc.kot.czubek + Y * (WYS * R * sy + 0.12), gladko(NG - 0.10, NG, t))
				pl = 18 * sin(t * 9)
			end
		end
	elseif not GOL and t > PCHA then -- pfffft: pętla wokół toru, który prowadzi obrona
		if t < W_LAPY then
			p += petla(t)
			rot *= KAT(0, 0, obrotPetli(t) + TAU * gladko(PETLA2 - 0.04, W_LAPY, t)) * KAT(0, 0.35 * sin(t * 34), 0)
			pl, plw = 40 * sin(t * 60), 0.62
		end
		if t > LAP then
			local h = t - LAP
			local ug = 0.26 * exp(-9 * h) * cos(26 * h)
			sy, sx = sy * (1 - ug), sx * (1 + 0.4 * ug)
			plw, pl = 0.72, 22 * sin(t * 10)
			-- odwraca się do bramkarza, pluje mu w nos i zadowolona wraca do nas
			local nos = self:_nos()
			local z = chwila(P.PLUJE - 0.06, P.PLUJE + 0.24, t, 0.14, 0.16)
			if nos and z > 0 then rot *= KAT(0, rad(66) * z, 0) * KAT(rad(38) * z, 0, 0) end -- bokiem do nas, żeby było widać, kto pluje
		end
	end
	if self.sc.kot.nurek and t > U1 and t < P.KOT_WPADA then self.kolceN = klucze(KOLCE, t, 2) end
	local nk = klucze(KOLCE, t, 2)
	o.kolce = if nk < 0.05 then 0 else function(i) return math.clamp(nk - i + 1, 0, 1) end
	o.kw = 0.72
	-- dokąd patrzy
	local zx, zy = 0, 0
	if t < 2.7 and t > P.SIADA then zx = 0.8 * STRONA * (if t > P.SZTURCH1 and t < P.SZTURCH1 + 0.15 then 0 else 1); zy = 0.35 end
	if t > P.MALA and t < P.ODPYCHA then zx, zy = 0.35, 0.15 end
	if t > P.CISZA and t < P.HIK then zx, zy = 0.5 * sin((t - P.CISZA) * 30), -0.2 end
	if GOL and t > TE + 0.2 and t < P.SPUSZCZA - 0.1 then zx = 0.8 * (if t < TE + 0.36 then 1 else -1) end
	if GOL and t > NG then zy = if t < P.BANKA then -0.7 else 0 end
	o.zr = { zx, zy }
	o.cf, o.R, o.s, o.duza = CF(p) * rot, R, V3(sx, sy, sz), R > 2.25
	o.pl, o.plw, o.ogon = pl, plw * (if R > 3 then 0.8 else 1), ogon
	local k = if GOL then gladko(11.16, TE, t) * (1 - gladko(P.SPUSZCZA, P.SPUSZCZA + 0.12, t)) else 0
	if k > 0.5 then o.ex, o.ey = 0.24, 0.30 else o.ex, o.ey = mix(0.41, 0.235, wielka), mix(0.31, 0.24, wielka) end
	r:ustaw(o)
	self.p, self.R, self.rot, self.sy = p, R, rot, sy
	-- ZAD: to, co wystaje za bramką, z naciągniętą siatką
	if GOL then
		local z = L.sprezyscie(udzial(TE - 0.10, TE + 0.14, t)) * (1 - gladko(P.SPUSZCZA, P.SPUSZCZA + 0.09, t))
		local od = 0.05 * sin(6 * t)
		Ryba.poloz(self.zad, BRAMA * CF(0, 5.2 * z + 0.1, -4.9 * z), V3(10.2 + od, 5.9 - od, 4.7) * z)
	end
end
function M:_nos() -- czubek nosa bramkarza, na boisku
	local g
	for _, c in self.sc.bramkarz.cz do if c.k == "Head" then g = c.m.CFrame end end
	return g and g * V3(0, 0.55 * 1.6, -1.05 * 1.6)
end

---------------------------------------------------------------- bramkarz przy korku: ryba wypycha go na bok, stoi przyciśnięty do słupka, żywy i zdziwiony
local OBOK = V3(10.6, 0, 1.6) -- w układzie bramki
local function odsun(ruch)
	return function(kot, t)
		ruch(kot, t)
		local w = gladko(11.06, TE + 0.02, t) * (1 - gladko(14.50, 15.2, t))
		if w <= 0 or not kot.baza then return end
		local p
		for _, c in kot.cz do if c.k == "LowerTorso" then p = c.m.Position end end
		if not p then return end
		local q = BRAMA:PointToObjectSpace(p)
		local baza = kot.baza
		local drzy = 0.12 * sin(t * 60) * exp(-5 * max(0, t - TE)) * (if t > TE then 1 else 0)
		kot.baza = CF(BX * ((OBOK.X - q.X + drzy) * w) + BZ * ((OBOK.Z - q.Z) * w)) * baza
		ruch(kot, t)
		kot.baza = baza
	end
end

-- głowa bramkarza wodzi za rybą: w tym czasie szyja dostaje dodatkowy obrót
local function zerka(ruch, od, do_, gdzie)
	return function(kot, t)
		local w = gladko(od, od + 0.12, t) * (1 - gladko(do_ - 0.14, do_, t))
		local g
		if w > 0 then for _, c in kot.cz do if c.k == "Head" then g = c.m.Position break end end end
		if not g then return ruch(kot, t) end
		local d = gdzie(t) - g
		local obr = KAT(0, w * math.clamp(math.atan2(d:Dot(BX), d:Dot(BZ)), -1.1, 1.1), 0) * KAT(w * math.clamp(math.atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z)), -0.35, 0.85), 0, 0)
		local zwykle = kot._od
		kot._od = function(s, a, b)
			local cf = zwykle(s, a, b)
			return if a == "UpperTorso" and b == "Head" then cf * obr else cf
		end
		ruch(kot, t)
		kot._od = nil
	end
end

---------------------------------------------------------------- laguna: woda rozlewa się z kałuży na całe boisko, po bokach plaża, nad nią słoneczne niebo
local WODA_Y = 0.05 -- wysokość tafli; każda następna warstwa leży odrobinę wyżej
function M:_laguna(t, kam)
	local od = 1 - gladko(P.ODPLYWA, P.ODPLYWA + 0.75, t)
	local ro = if t < P.LAGUNA then 0 else (2 + 138 * udzial(P.LAGUNA, P.LAGUNA + 1.05, t) ^ 2.1) * od ^ 1.6
	local C = if t < 8 then START else V3(B0.X, 0, B0.Z)
	local function lezy(x, r, y, p) Ryba.poloz(x, if r > 0.05 then CF(p.X, y, p.Z) else nil, if r > 0.05 then V3(r, 1, r) else 0) end
	lezy(self.tafla, ro, WODA_Y, C)
	lezy(self.brzeg, if ro < 120 then ro * 1.02 else 0, WODA_Y + 0.05, C)
	for i, k in Laguna.KAWALKI do -- blaski wyskakują, gdy dojdzie do nich fala, i kołyszą się razem z wodą
		local p = BRAMA * V3(k[1] + 0.5 * sin(0.9 * t + i), 0, k[2] + 0.4 * sin(0.7 * t + 2 * i))
		local d = (V3(p.X, 0, p.Z) - C).Magnitude
		local w = if t > 5.3 and k[2] > 40 then 0 else gladko(d - 2, d + 16, ro) -- od siłowania kamera patrzy na bramkę: tego, co za nią, nie rysujemy
		Ryba.poloz(self.blaski[i], if w > 0.03 then CF(p.X, WODA_Y + 0.02, p.Z) * BRAMA.Rotation else nil, if w > 0.03 then V3(w, 1, w) else 0)
	end
	for i = 1, 3 do -- plaże wysuwają się spod płotów, trzecia to mielizna, na której stoi bramka
		local w = if i == 3 then gladko(DROGA - 6, DROGA + 16, ro) else gladko(12, 46, ro)
		local z = if i == 1 then 1 else -1
		local cf = if i == 3 then BRAMA * CF(0, WODA_Y + 0.026, -2.2 - 4.2 * (1 - w)) * KAT(0, pi / 2, 0) else BRAMA * CF(z * (Laguna.PLAZA.x + 4.2 * (1 - w)), WODA_Y + 0.03, Laguna.PLAZA.z) * (if z < 0 then KAT(0, pi, 0) else CFrame.identity)
		Ryba.poloz(self.plaze[i], if w > 0.03 then cf else nil, if w > 0.03 then V3(w, 1, 1) else 0)
		Ryba.poloz(self.fale[i], if w > 0.03 then cf * CF(0.9 * sin(1.3 * t + i), 0.012, 0) else nil, if w > 0.03 then V3(w, 1, 1) else 0)
	end
	for i, q in PALMY do -- palmy wyskakują, gdy dojdzie do nich fala, i kołyszą się na wietrze
		local w = if i > 2 and (t > 5.3 or t > U1 + 0.2 and PATRZY and PATRZY:Dot((q[1] - kam).Unit) < 0.62) then 0 else L.sprezyscie(udzial(0, 1, (ro - (q[1] - C).Magnitude) / 34)) * od
		Ryba.poloz(self.palmy[i], if w > 0.03 then CF(q[1]) * KAT(0, q[2], 0) * KAT(rad(1.6 * sin(1.1 * t + i)), 0, rad(1.6 * sin(1.4 * t + 2 * i))) else nil, if w > 0.03 then q[3] * w else 0)
	end
	local n = gladko(P.PLUM, P.LAGUNA + 0.80, t) * od
	Ryba.poloz(self.niebo, if n > 0.004 then CF(kam.X, 128 * (1 - n), kam.Z) * BRAMA.Rotation * KAT(0, 0.004 * (t - 7), 0) else nil, if n > 0.004 then 122 else 0)
	-- cień ryby na wodzie
	local p, R = self.p, self.R
	local c = if t > P.WYNURZA and t < KONIEC_R and R then R * (1 - 0.5 * gladko(1, 16, p.Y)) else 0
	lezy(self.cien, if ro > 6 then c else 0, WODA_Y + 0.035, p)
end

---------------------------------------------------------------- kałuże i bańki
local function kaluza(x, y) -- plama z pikseli: jasny brzeg, turkus, odblask
	local r = sqrt(x * x + y * y) + 0.10 * sin(3 * math.atan2(y, x) + 0.6) + 0.05 * sin(5 * math.atan2(y, x))
	if r > 0.90 then return nil end
	if r > 0.74 then return RGB(214, 250, 250), 0.10 end
	if x < -0.05 and x > -0.45 and y > 0.22 and y < 0.42 then return RGB(236, 255, 255), 0.08 end
	return if r > 0.45 then RGB(64, 196, 214) else RGB(28, 152, 184), 0.06
end
function M:_kaluze(t)
	local O = P.ODBICIA
	local s = L.sprezyscie(udzial(P.KALUZA, P.KALUZA + 0.16, t)) * (1 + 0.06 * sin(t * 9)) * (1 - gladko(P.LAGUNA + 0.10, P.LAGUNA + 0.3, t))
	Ryba.poloz(self.kaluza, if s > 0.03 then CF(START + Y * 0.02) else nil, if s > 0.03 then V3(2.1 * s, 1, 2.1 * s) else 0)
	-- kręgi na wodzie: rozchodzą się spod ryby przy lądowaniu, szturchnięciach i odbiciach
	local nr = 0
	local function krag(p, c, r0, r1, dl)
		nr += 1
		local e = udzial(c, c + dl, t)
		local r = if e > 0 and e < 1 then mix(r0, r1, wyjscie(e, 2)) else 0
		Ryba.poloz(self.kregi[nr], if r > 0 then CF(p.X, WODA_Y + 0.06 + 0.004 * nr, p.Z) * KAT(0, 1.7 * nr, 0) else nil, if r > 0 then V3(r, 1, r) else 0)
	end
	krag(START, if t < P.SZTURCH1 then P.SIADA elseif t < P.SZTURCH2 then P.SZTURCH1 else P.SZTURCH2, 1.0, 4.2, 0.5)
	krag(START, P.SIADA + 0.16, 1.0, 3.2, 0.5)
	for i, c in O do krag(tor(c), c, 1.4 + 0.4 * i, 4.4 + 1.3 * i, 0.55) end
end
function M:_banka(i, p, s, kam) Ryba.poloz(self.banki[i], if s > 0.02 then CFrame.lookAt(p, kam) else nil, s) end
function M:_banki(t, kam)
	local n = #self.banki
	local uz = 0
	local function daj(p, s)
		if uz < n - 1 then
			uz += 1
			self:_banka(uz, p, s, kam)
		end
	end
	-- przy każdym PUF kilka baniek ucieka na boki i w górę
	for j, q in PUFY do
		local e = (t - q[1]) / (0.7 * q[4])
		if e > 0 and e < 1 and self.p then
			for i = 1, 5 do
				local a = TAU * (i / 5 + los(j, 7))
				local v = W_PRAWO * cos(a) + Y * (0.55 + 0.6 * sin(a)) + KU * 0.35
				local sr = if t < KON then self.p else PK + KU * q[3]
				daj(sr + v * (q[3] * (1.0 + 0.9 * wyjscie(e, 2))) + Y * (1.6 * e), (0.9 + 0.8 * los(i, j)) * (0.6 + 0.25 * q[3]) * min(1, e * 8) * (1 - gladko(0.7, 1, e)))
			end
		end
	end
	if not GOL then
		-- smuga bąbelków: każdy zostaje tam, gdzie minęła go ryba, i powoli płynie w górę
		local s0 = udzial(PETLA, LAP, t)
		for i = 1, 15 do
			local tb = PETLA + 0.03 + (W_LAPY - 0.06 - PETLA) * (i - 1) / 14
			local e = t - tb
			if e > 0 and e < 1.15 then
				local baza = PK:Lerp(self.baza, udzial(PETLA, LAP, tb) / max(0.01, s0))
				daj(baza + petla(tb) + V3(los(i, 81) - 0.5, los(i, 82) - 0.5 + 1.3 * e, los(i, 83) - 0.5) * 1.1, (0.85 + 0.17 * promien(tb) + 0.6 * los(i, 84)) * min(1, e * 9) * (1 - gladko(0.65, 1.15, e)))
			end
		end
		self:_banka(n, ZERO, 0, kam)
		for i = uz + 1, n - 1 do self:_banka(i, ZERO, 0, kam) end
		return
	end
	-- korek: bańki wylatują spod poprzeczki
	for i = 1, 9 do
		local e = (t - TE - 0.05 * los(i, 3)) / (0.8 + 0.5 * los(i, 4))
		if e > 0 and e < 1 then daj(BRAMA * V3((los(i, 5) - 0.5) * 17, 5 + 5 * wyjscie(e, 2) + 2 * los(i, 6), 1.5 + 4 * e), (1.6 + 1.4 * los(i, 8)) * min(1, 8 * e) * (1 - gladko(0.75, 1, e))) end
	end
	-- jedna wielka bańka z dzióbka na koniec
	local e = t - P.BANKA
	local b = 0
	if e > 0 and self.ryba.usta and t < P.WSKAKUJE then
		b = 2.6 * wyjscie(udzial(0, 0.26, e), 2) * (1 + 0.05 * sin(9 * e)) * (1 - gladko(0.86, 0.90, e))
		local puszcza = gladko(0.24, 0.9, e)
		self:_banka(n, self.ryba.usta * V3(-0.60 * b, 0.26 * b, -0.24 * b) + Y * (2.0 * puszcza) + W_PRAWO * (2.2 * puszcza), b, kam)
	else
		self:_banka(n, ZERO, 0, kam)
	end
	for i = uz + 1, n - 1 do self:_banka(i, ZERO, 0, kam) end
end

---------------------------------------------------------------- kostki: woda, piana, powietrze
function M:_plusk(p, e, R, n, z) -- korona wody na murawie
	if e <= 0 or e > 0.8 then return end
	local roj = self.roj
	Mix.wybuch(roj, n, p + Y * 0.2, e, { zas = 1.5 * R, zyc = if z < 20 then 0.62 else 0.40, bok = 0.24 + 0.08 * R, spad = 26, kier = Y * (3.6 + 0.5 * R), ton = WODA, ziarno = z, dol = 0 })
	local q = e / 0.5
	if q < 1 then Mix.pierscien(roj, 18, CF(p + Y * 0.22), R * (0.9 + 1.3 * wyjscie(q, 2)), (0.24 + 0.11 * R) * min(1, q * 12) * (1 - gladko(0.35, 1, q)), function(_, j) return if j % 3 == 0 then 1 else 2 end) end
end
function M:_kostki(t, kam)
	local roj = self.roj
	local p, R = self.p, self.R
	local ku = (kam - p).Unit
	self:_plusk(START, t - P.PLUM - 0.03, 1.0, 14, 11)
	self:_plusk(START, t - P.WYNURZA + 0.02, 1.5, 22, 12)
	self:_plusk(START, t - P.SIADA, 1.1, 12, 13)
	for i, s in P.ODBICIA do self:_plusk(tor(s), t - s, 1.3 + 0.62 * i, 14 + 4 * i, 20 + i) end
	-- PUF: jasny krąg dookoła ryby
	for j, q in PUFY do
		local e = (t - q[1]) / (0.34 * q[4])
		if e > 0 and e < 1 then
			Mix.pierscien(roj, 22, stoi(p + ku * 0.1, ku), q[3] * (1.10 + 0.75 * wyjscie(e, 2)), (0.14 + 0.10 * q[3]) * min(1, e * 10) * (1 - gladko(0.3, 1, e)), function(_, i) return if i % 3 == 0 then 6 elseif i % 3 == 1 then 1 else 2 end, { faza = 0.3 * j })
		end
	end
	local e = t - U1
	if e > 0 and e < 0.4 then Mix.pierscien(roj, 20, stoi(START + Y * 1.4 + KIER * (1.5 * e), KIER), 1.2 + 3.2 * wyjscie(e / 0.4, 2), 0.28 * (1 - gladko(0.3, 1, e / 0.4)), function(_, j) return if j % 3 == 0 then 1 else 6 end) end
	if t > U1 + 0.04 and t < KON then -- krople za rybą
		Mix.wstega(roj, 14, function(x) return tor(max(U1, t - 0.03 - 0.20 * x)) end, function(x) return (0.30 + 0.12 * R) * (1 - x) ^ 0.8 * (1 - gladko(KON - 0.1, KON, t)) end, function(x, j) return if j % 3 == 0 then 1 elseif x < 0.5 then 2 else 3 end)
	end
	e = t - KON -- plask o obronę
	if e > 0 and e < 0.6 then
		local q = e / 0.6
		Mix.pierscien(roj, 30, stoi(PK + KU * (0.6 + 1.2 * q), KU), 3.6 + 4.6 * wyjscie(q, 2), 0.66 * min(1, q * 12) * (1 - gladko(0.35, 1, q)), function(_, j) return if j % 3 == 0 then 6 elseif j % 3 == 1 then 1 else 2 end)
		Mix.wybuch(roj, 22, PK + KU, e, { zas = 6.5, zyc = 0.6, bok = 0.5, spad = 12, kier = KU * 2 + Y * 3, ton = WODA, ziarno = 5 })
	end
	-- POWIETRZE z dzióbka, zawsze przez dzióbek
	local usta = self.ryba.usta
	local function pfff(sila, n, dl, z)
		if sila > 0.03 and usta then Mix.plomien(roj, n, usta.Position + usta.LookVector * 0.1 * R, usta.LookVector + Y * 0.12, dl, (0.28 + 0.16 * R) * sila, t * 1.8, z, PIANA) end
	end
	pfff(chwila(P.PUSZCZA + 0.05, P.MALA - 0.06, t), 26, 2.2 + 1.3 * R, 31)
	if t > P.WCIAGA and t < P.CISZA - 0.04 and usta then -- nabiera powietrza: kostki lecą do dzióbka
		for i = 1, 20 do
			local x = (t * 3.2 + los(i, 41)) % 1
			local a = TAU * los(i, 42)
			local q = usta * V3(cos(a) * 3.4 * (1 - x), sin(a) * 3.0 * (1 - x), -5.2 * (1 - x))
			roj:grupa(q)
			roj:kostka(q, 0.42 * gladko(0, 0.3, x) * (1 - 0.6 * x) * chwila(P.WCIAGA + 0.05, P.CISZA - 0.08, t), PIANA[i % 3 + 1])
		end
	end
	if t > P.KOT_WPADA then self:_rurka(t) end
	if t > P.HIK then -- „hik”: trzy małe kreski nad głową
		e = (t - P.HIK) / 0.16
		if e < 1 then
			for i = -1, 1 do
				local q = p + (Y * cos(0.5 * i) + W_PRAWO * sin(0.5 * i)) * (R * (1.1 + 0.22 * e)) + ku * 0.5
				roj:grupa(q, CFrame.lookAlong(ZERO, ku) * KAT(0, 0, 0.5 * i))
				roj:kostka(q, V3(0.28, 0.95, 0.28) * (1 - e * e), 6)
			end
		end
	end
	e = t - P.PUUUF
	if e > 0 and e < 0.4 then -- podmuch: krąg dookoła ryby i drugi, który rozchodzi się po wodzie
		local q = e / 0.4
		local ton = function(_, j) return if j % 3 == 0 then 6 elseif j % 3 == 1 then 1 else 2 end
		Mix.pierscien(roj, 24, CF(PK.X, 0.55, PK.Z), 7 + 12 * wyjscie(q, 2), 1.3 * min(1, q * 12) * (1 - gladko(0.45, 1, q)), ton, { faza = 0.1 })
		Mix.pierscien(roj, 30, stoi(p, KU), 8.6 + 8 * wyjscie(q, 2), 1.35 * min(1, q * 12) * (1 - gladko(0.45, 1, q)), ton)
	end
	if GOL then self:_poGolu(t, usta) else self:_poObronie(t, usta, pfff) end
end
-- rurka między pyszczkami: widać, jak każdy dmuch jedzie nią do ryby
function M:_rurka(t)
	local kot, usta = self.sc.kot, self.ryba.usta
	local w = gladko(P.KOT_WPADA + 0.16, P.KOT_WPADA + 0.26, t) * (1 - gladko(P.ODPYCHA - 0.01, P.ODPYCHA + 0.03, t))
	if w < 0.05 or not usta or not kot.pyszczek then return Ryba.poloz(self.rurka, nil, 0) end
	local a = kot.pyszczek
	local b = usta.Position + usta.LookVector * 0.02
	local dl = (b - a).Magnitude
	Ryba.poloz(self.rurka, CFrame.lookAt((a + b) / 2, b), V3(3.6, 3.6, dl) * w)
	for i, s in P.DMUCHA do
		local x = udzial(s - 0.02, s + 0.08, t)
		if x > 0 and x < 1 then
			local q = a:Lerp(b, x)
			self.roj:grupa(q, CFrame.lookAt(a, b).Rotation)
			self.roj:kostka(q, V3(0.95, 0.95, 0.7), 5)
			self.roj:kostka(a:Lerp(b, max(0, x - 0.3)), V3(0.75, 0.75, 0.5), 5)
		end
	end
end
function M:_poGolu(t, usta)
	local roj = self.roj
	local e = t - TE
	if e > 0 and e < 0.9 then -- KOREK: korona wody dookoła całej bramki
		local q = e / 0.9
		roj:grupa(BRAMA.Position, BRAMA.Rotation)
		for i = 1, 44 do
			local x = (i - 0.5) / 44
			local a = pi * x
			local v = V3(-cos(a), 0.15 + sin(a), 0)
			local s = 0.7 + 0.6 * los(i, 61)
			local pp = BRAMA * (V3(-8.4 * cos(a), 7.6 * min(1, 1.35 * sin(a)), 1.2) + v * (5.5 * s * wyjscie(q, 2)) + V3(0, -9 * e * e, 2.5 * q))
			roj:kostka(pp, (0.55 + 0.5 * los(i, 62)) * min(1, q * 14) * (1 - gladko(0.4 + 0.2 * los(i, 63), 1, q)), WODA[i % #WODA + 1])
		end
	end
	if t > P.SPUSZCZA and t < NG then -- balon: smuga powietrza i kropli za dzióbkiem
		Mix.wstega(roj, 34, function(x) return balon(max(P.SPUSZCZA, t - 0.02 - 0.24 * x)) end, function(x) return 0.62 * (1 - x) ^ 0.7 * (1 - gladko(NG - 0.12, NG, t)) end, function(x, j) return if j % 3 == 0 then 1 elseif x < 0.4 then 2 else 3 end)
	end
	local kot = self.sc.kot
	e = t - NG
	if e > 0 and e < 0.4 then Mix.pierscien(roj, 16, CF(self.p - Y * 0.6), 1.0 + 1.6 * wyjscie(e / 0.4, 2), 0.24 * (1 - gladko(0.3, 1, e / 0.4)), function(_, j) return if j % 2 == 0 then 1 else 2 end) end
	e = t - P.WSKAKUJE
	if e > 0 and e < 0.5 and kot.czubek then Mix.wybuch(roj, 20, balon(P.WSKAKUJE), e, { zas = 2.6, zyc = 0.45, bok = 0.36, spad = 10, ton = WODA, ziarno = 91, dol = false }) end
end
function M:_poObronie(t, usta, pfff)
	local roj = self.roj
	pfff(chwila(P.PAZUREK + 0.02, LAP - 0.12, t), 26, 2.4 + 0.6 * self.R, 33)
	local s0 = udzial(PETLA, LAP, t)
	for i = 1, 44 do -- drobne kostki piany wzdłuż pętli
		local tb = PETLA + (W_LAPY - 0.04 - PETLA) * (i - 1) / 43
		local e = t - tb
		if e > 0 and e < 0.75 then
			local q = PK:Lerp(self.baza, udzial(PETLA, LAP, tb) / max(0.01, s0)) + petla(tb) + V3(los(i, 85) - 0.5, los(i, 86) - 0.5 - 0.8 * e, los(i, 87) - 0.5) * (0.6 + 0.28 * promien(tb))
			roj:grupa(q)
			roj:kostka(q, (0.30 + 0.06 * promien(tb) + 0.25 * los(i, 88)) * min(1, e * 14) * (1 - gladko(0.3, 0.75, e)), PIANA[i % 3 + 1])
		end
	end
	local e = t - P.PAZUREK
	if e > 0 and e < 0.4 then Mix.pierscien(roj, 14, stoi(PK + KU * 0.8, KU), 0.6 + 2.2 * wyjscie(e / 0.4, 2), 0.26 * (1 - gladko(0.3, 1, e / 0.4)), function(_, j) return if j % 2 == 0 then 1 else 6 end) end
	e = t - LAP
	if e > 0 and e < 0.5 then Mix.wybuch(roj, 14, self.p, e, { zas = 2.4, zyc = 0.45, bok = 0.30, spad = 9, ton = WODA, ziarno = 71, dol = false }) end
	-- pluje: strumyczek łukiem prosto w nos
	local nos = self:_nos()
	if nos and usta and t > P.PLUJE and t < P.PLUJE + 0.62 then
		local a = usta.Position
		local dl = (nos - a).Magnitude
		local h = 0.30 * dl + 0.5
		roj:grupa(a)
		for i = 1, 16 do
			local x = (t - P.PLUJE) / 0.16 - (i - 1) / 16 * 1.6
			if x > 0 and x < 1 then
				roj:kostka(a:Lerp(nos, x) + Y * (4 * h * x * (1 - x)), 0.24 + 0.12 * x, i % 3 + 1)
			end
		end
		e = t - P.PLUJE - 0.15
		if e > 0 then Mix.wybuch(roj, 16, nos, e, { zas = 1.7, zyc = 0.42, bok = 0.26, spad = 12, kier = (nos - a).Unit * -0.6 + Y * 0.8, ton = WODA, ziarno = 75, dol = false }) end
	end
	-- z kotka też schodzi powietrze
	local kot = self.sc.kot
	if kot.pyszczek and Kot.SCENA then
		local s = chwila(P.WYDECH + 0.03, P.USIADL - 0.06, t)
		if s > 0.03 then Mix.plomien(roj, 18, kot.pyszczek, Kot.SCENA[2] + Y * 0.15 + W_PRAWO * 0.5, 3.0, 0.62 * s, t * 1.8, 37, PIANA) end
		e = t - P.USIADL
		if e > 0 and e < 0.5 then Mix.wybuch(roj, 10, Kot.SCENA[1] + Y * 0.25, e, { zas = 2.2, zyc = 0.45, bok = 0.30, spad = 4, kier = Y * 1.0, ton = PIANA, ziarno = 78 }) end
	end
	e = t - P.PILKA
	if e > 0 and e < 0.5 then Mix.wybuch(roj, 18, self.p, e, { zas = 2.4, zyc = 0.45, bok = 0.32, spad = 10, ton = WODA, ziarno = 92, dol = false }) end
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	sc.bramkarz.ustaw, sc.kot.ustaw = nil, nil -- drugi wynik dostaje kopie kotków z pierwszego, razem z tym, co niżej
	if GOL then
		sc.bramkarz.ustaw = zerka(odsun(sc.bramkarz.ustaw), P.SPUSZCZA + 0.10, NG + 0.5, balon)
	else
		sc.bramkarz.ustaw = zerka(sc.bramkarz.ustaw, P.PAZUREK + 0.04, LAP - 0.06, function(t) return PK + petla(t) end)
	end
	local ruch = sc.kot.ustaw
	sc.kot.ustaw = function(kot, t) -- kotek patrzy na rybę
		if t > P.KOT_WPADA - 0.1 and t < P.ODPYCHA + 0.4 then
			kot.cel = przyObronie(t, PK, promien(t), 1)
		elseif GOL and t > 11 then
			kot.cel = balon(t)
		elseif t < P.WYNURZA then
			kot.cel = V3(B0.X, 0.2, B0.Z)
		else
			kot.cel = if t > PCHA then PK + petla(t) else M.pilka(t)
		end
		ruch(kot, t)
	end
	s.ryba = Ryba.nowa(dom)
	s.zad = Ryba.kopia(dom, DaneZ, "Zad")
	s.rurka = Ryba.kopia(dom, DaneR, "Rurka")
	s.rurka.b = V3(s.rurka.b.X, s.rurka.b.Y, 1) -- długość podaje się wprost w studach
	s.banki, s.kregi, s.blaski, s.plaze, s.fale, s.palmy = {}, {}, {}, {}, {}, {}
	local function rzecz(m, nazwa)
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false, w = ZERO }
	end
	local function kopie(lista, n, m, nazwa) for i = 1, n do lista[i] = rzecz(if i == 1 then m else m:Clone(), nazwa) end end
	s.niebo, s.tafla, s.brzeg, s.cien = rzecz(Laguna.niebo(), "Niebo"), rzecz(Laguna.tafla(), "Tafla"), rzecz(Laguna.brzeg(), "Brzeg"), rzecz(Laguna.cien(), "Cien")
	kopie(s.blaski, #Laguna.KAWALKI, Laguna.blaski(), "Blaski")
	kopie(s.plaze, 3, Laguna.plaza(), "Plaza")
	kopie(s.fale, 3, Laguna.fala(), "Fala")
	kopie(s.palmy, 4, Laguna.palma(), "Palma")
	kopie(s.kregi, 5, Laguna.krag(), "Krag")
	for i = 1, 16 do s.banki[i] = Ryba.kopia(dom, DaneR, "Babel") end
	s.kaluza = rzecz(L.plaskorzezba(18, 1, kaluza, { lezy = true, tyl = 0 }), "Kaluza")
	s.roj = Mix.roj(dom, 130, TONY, { obr = CFrame.identity })
	s.siatkaP = sc.bramka.siatka.Transparency
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- słońce odbite od wody: bez niego przód wielkiej ryby (stoi pod światło) był brudnobrązowy
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 244, 214), 44, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.roj:schowaj()
	self.lampa.Brightness = 0
	self.ryba:schowaj()
	for _, x in { self.zad, self.rurka, self.kaluza, self.niebo, self.tafla, self.brzeg, self.cien } do Ryba.poloz(x, nil, 0) end
	for _, l in { self.banki, self.kregi, self.blaski, self.plaze, self.fale, self.palmy } do for _, x in l do Ryba.poloz(x, nil, 0) end end
	self.sc.bramka.siatka.Transparency = self.siatkaP
end
local UGI = { { P.SPUSZCZA, 2.4 }, { P.SPUSZCZA + 0.12, -0.7 }, { P.SPUSZCZA + 0.28, 0.35 }, { P.SPUSZCZA + 0.5, 0 } }
local LAMPA = 0.7 -- podgląd nie rysuje lamp: siła na wzór bracia (0,9 w nocy), w dzień mniej
function M:ustaw(t, r)
	local kam = L.gdzieKamera()
	local pb = L.P(r.p)
	self.roj.obr = if t < KON then CFrame.lookAlong(ZERO, KIER) else BRAMA.Rotation
	self.roj:zacznij()
	L.naBoisku(function()
		self:_ryba(t, pb, kam)
		self:_laguna(t, kam)
		self:_kaluze(t)
		self:_banki(t, kam)
		self:_kostki(t, kam)
		if t < P.KOT_WPADA or t > P.ODPYCHA + 0.1 then Ryba.poloz(self.rurka, nil, 0) end
		self.lampa.Brightness = LAMPA * gladko(P.WYNURZA, P.SIADA, t) * (1 - gladko(KONIEC_R - 0.5, KONIEC_R, t))
		local ku = poziom(kam - self.p, BZ)
		self.lampaZ.WorldPosition = L.W(CF(self.p + ku * (6 + 1.3 * promien(t)) + Y * (2 + 0.5 * promien(t)))).Position
	end)
	self.roj:skoncz()
	local pil = self.sc.pilka.m
	if (t > P.WYNURZA - 0.03 and t < KONIEC_R) or (t > P.PLUM and t < 1 and pb.Y < -0.95) then pil.Transparency = 1 end -- piłka jest rybą (init.luau co klatkę włącza ją z powrotem)
	local korek = GOL and t > TE - 0.04 and t < P.SPUSZCZA + 0.10
	self.sc.bramka.siatka.Transparency = if korek then 1 else self.siatkaP -- siatka jest wtedy naciągnięta na rybie (DaneZadu)
	self.sc.bramka:ustaw(HIT, if GOL and t > P.SPUSZCZA then klucze(UGI, t, 2) else 0, 0, 0)
	self.sc.bramka:swiec(0, TONY[6])
end
local SILA = { { P.WYNURZA, 0.15 }, { U1, 0.2 }, { KON, 0.4 }, { P.ODPYCHA, 0.25 }, { P.PUUUF, 0.36 }, { TE, if GOL then 0.45 else 0 } }
function M:sila(t)
	local w = 0
	for _, x in SILA do w = max(w, x[2] * gladko(x[1] - 0.05, x[1], t) * (1 - gladko(x[1] + 0.03, x[1] + 0.45, t))) end
	return w
end
return M
