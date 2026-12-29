--!native
-- Olbrzymi kot z czerwonej włóczki (DaneBestii: modele/skille/bracia_bestia.py): same pozy i kości. Gdzie i kiedy biegnie, mówi Strzal.luau.
-- Stoi na ziemi w zerze układu `cf`, przodem do −Z; w skali 1 ma ok. 14 studów długości i 16 wysokości (z uszami). oczy: "A" bursztyn (kotek), "B" lód (brat), "AB" po jednym z każdego (spleceni w jednego).
-- Poza to tabela kątów w stopniach. Prawa łapa ma w nazwie p, lewa l:
--   k klatka w górę, ks w lewo, kr przechył; g głowa w górę, gs w lewo, gr przechył; z rozwarcie paszczy; u uszy do tyłu
--   rp/rl ramię w przód, bp/bl ramię w bok, dp/dl przedramię w przód, wp/wl o ile ramię się wyciąga (nitka się rozwija; 1 = dwa razy dłuższe), l wielkość przednich łap
--   up/ul udo w przód, tp/tl stopa w przód; o ogon w górę (każdy człon), os ogon w bok; zx, zy: gdzie patrzą źrenice (−1…1, w prawo kota i w górę), zs: jak są szerokie; b: brwi (na plusie groźne, na minusie zmartwione), m: 0–1 zamknięte oczy
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneBestii)
local V3, CF, KAT, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min
local gladko = L.gladko
local B = {}
B.__index = B
local ZERO = { k = 0, ks = 0, kr = 0, g = 0, gs = 0, gr = 0, z = 0, u = 0, rp = 0, rl = 0, bp = 0, bl = 0, dp = 0, dl = 0, wp = 0, wl = 0, l = 1, up = 0, ul = 0, tp = 0, tl = 0, o = 0, os = 0, zx = 0, zy = 0, zs = 1, b = 12, m = 0 }
local POZY = {}
B.POZY = POZY
local function poza(n, w)
	local p = table.clone(ZERO)
	for k, v in w do p[k] = v end
	POZY[n] = p
end
poza("STOI", {})
poza("WYCIAGNIETY", { k = 10, g = 10, rp = 74, rl = 64, dp = 16, dl = 14, wp = 0.8, wl = 0.5, l = 1.1, up = -62, ul = -54, tp = -20, tl = -16, o = -16, u = 24, z = 16, zs = 0.8 }) -- w locie, łapy przed sobą
poza("ZEBRANY", { k = -14, g = 8, rp = -34, rl = -26, dp = -34, dl = -30, up = 44, ul = 36, tp = 10, tl = 6, o = 10, u = 18, z = 4, zs = 0.9 }) -- środek galopu: tylne łapy przed przednimi
poza("Z_BOKU", { k = 12, g = 8, gs = -48, gr = -6, rp = 88, rl = 70, bp = 14, bl = 14, dp = 18, dl = 24, wp = 0.8, wl = 0.6, l = 1.2, up = -40, ul = -62, tp = -26, tl = -20, o = 6, u = 30, z = 24, zs = 0.75 }) -- skok widziany z boku: buzia do widza
-- siłowanie: ramiona prowadzi `siegnij`, a głowę `patrzy`, więc tu są tylko tułów, uszy i ogon
poza("TRZYMA", { k = -20, g = 0, rp = 66, rl = 84, bp = 10, bl = 10, l = 1.0, up = -26, ul = 10, tp = 8, o = 8, u = 6, z = 0 })
poza("PCHA", { k = -28, g = 0, rp = 80, rl = 96, bp = 10, bl = 10, l = 1.05, up = -52, ul = -16, tp = -4, tl = -10, o = 20, u = 34, z = 7, zs = 0.7 })
poza("STAJE", { k = 34, ks = -6, g = 0, gs = -46, gr = 4, rp = 176, rl = 122, bp = 26, bl = 34, dp = -24, dl = 26, wp = 0.9, wl = 0.9, l = 1.3, up = 22, ul = 14, tp = -6, tl = -4, o = -6, u = 10, z = 34, zs = 0.7 }) -- staje dęba przed ostatnim ciosem
poza("WALI", { k = -26, ks = -8, g = -10, gs = -34, gr = 0, rp = 64, rl = 76, bp = 6, bl = 6, dp = 8, dl = 6, wp = 1.2, wl = 1.2, l = 1.3, up = -26, ul = -30, tp = -14, tl = -10, o = 30, u = 40, z = 20, zs = 0.6 })
poza("ODRZUT", { k = 26, ks = 6, g = 2, gs = -62, gr = 16, rp = 58, rl = 82, bp = 26, bl = 30, dp = 40, dl = 34, wp = 0.3, wl = 0.4, l = 1.2, up = 46, ul = 30, tp = 24, tl = 18, o = -22, u = 50, z = 30, zs = 1.25, b = -18 }) -- przegrywa: odrzucony do tyłu, uszy po sobie, wielkie źrenice, buzia do widza
function B.miedzy(a, b, x)
	local w = {}
	for n, v in a do w[n] = v + (b[n] - v) * x end
	return w
end
-- galop: x to liczba kroków; zwraca pozę, wysokość nad ziemią (studów w skali 1) i pochylenie całego ciała
function B.galop(x)
	local f = x % 1 -- 0 zebrany na ziemi, 0,25 wybicie, 0,5 wyciągnięty w powietrzu, 0,85 lądowanie na przednich łapach
	local a = 0.5 - 0.5 * cos(2 * pi * f)
	local w = B.miedzy(POZY.ZEBRANY, POZY.WYCIAGNIETY, a)
	w.rl -= 12 * sin(2 * pi * f)
	w.ul += 10 * sin(2 * pi * f)
	w.os = 16 * sin(2 * pi * x * 0.5)
	return w, 2.0 * a ^ 1.3, rad(7 * sin(2 * pi * (f + 0.02)))
end

---------------------------------------------------------------- budowa
local STAW = {}
for _, k in Dane.kosci do STAW[k[1]] = V3(k[3], k[4], k[5]) end
local RAMIE, LAPA = STAW.RamieP.Y - STAW.LapaP.Y, STAW.LapaP.Y -- długość ramienia (od barku do łapy) i łapy (do poduszek)
-- Kość bez własnej siatki bierze siatkę bliźniaczej: lewa strona prawej, drugi człon ogona pierwszego. Mniej siatek do zbudowania, więc strzał szybciej się wczytuje.
local function blizniak(n)
	if n:sub(1, 5) == "Ogon2" then return "Ogon1" .. n:sub(6) end
	return (n:gsub("L$", "P"):gsub("LZarys$", "PZarys"))
end
B.SIATKI = {} -- nazwy kości z własną siatką (Strzal.luau buduje je naraz)
for _, d in Dane.siatki do table.insert(B.SIATKI, d.kosc) end
B.DANE = Dane
function B.nowa(dom)
	local rz = Mix.rzezba(dom, Dane)
	for _, x in rz.lista do
		if not x.m then
			x.m = Mix.czesc(Dane, blizniak(x.nazwa)):Clone()
			x.b, x.m.Name, x.m.Transparency, x.m.Parent = x.m.Size, "Rzezba" .. x.nazwa, 1, dom
		end
		x.baza = x.nazwa:gsub("Zarys$", "") -- zarys chodzi za swoją kością
	end
	return setmetatable({ rz = rz, oczy = "" }, B)
end
function B:schowaj() self.rz:schowaj() end
-- przod: kot biegnie prosto na kamerę, więc tylnych łap i ogona nie widać i nie trzeba ich rysować; bok: w skoku widać go z boku, więc nie rysuje się dalsza tylna noga
local DALSZA = { UdoL = true, StopaL = true }
local TYL = { Biodra = true, Ogon1 = true, Ogon2 = true, Ogon3 = true, UdoP = true, UdoL = true, StopaP = true, StopaL = true }
function B:_widok(w)
	if self.widok == w then return end
	self.widok = w
	for _, x in self.rz.lista do
		if x.nazwa:sub(1, 3) ~= "Oko" then x.m.Transparency = if w == "przod" and TYL[x.baza] or w == "bok" and DALSZA[x.baza] then 1 else 0 end
	end
end
local function rozmiar(rz, n, r) -- kość i jej zarys
	for _, k in { rz.k[n], rz.k[n .. "Zarys"] } do
		k.skala = nil -- rozmiar ustawiony ręcznie
		k.m.Size = k.b * r
	end
end
-- cf: układ sceny (albo boiska w L.naBoisku); t porusza ogonem i uszami, żeby nic nie stało w miejscu
-- o: { przod, bok, patrzy = dokąd zwrócona jest buzia (obrót na boisku, −Z do przodu), waga = 0–1 jak mocno }
function B:ustaw(cf, skala, p, oczy, t, o)
	local rz = self.rz
	if skala < 0.03 then return self:schowaj() end
	local f = t * 9
	local klatka = KAT(rad(p.k), rad(p.ks), rad(p.kr))
	local buzia = KAT(0, rad(p.gs), 0) * KAT(rad(p.g - 0.5 * p.k), 0, rad(p.gr))
	if o and o.patrzy then
		local x = o.waga or 1
		local cel = (L.W(cf).Rotation * klatka):Inverse() * o.patrzy
		buzia = if x >= 1 then cel else buzia:Lerp(cel, x)
	end
	local pow = 1 - 0.92 * p.m -- powieki
	local zr = CF(V3(p.zx * 1.5, p.zy * 1.2, 0) * (0.5 * Dane.krok * skala))
	local q = {
		Klatka = klatka,
		Glowa = buzia * KAT(rad(1.2 * sin(f * 0.7)), 0, rad(1.5 * sin(f))),
		Zuchwa = KAT(rad(-p.z), 0, 0),
		UchoP = KAT(rad(-p.u + 4 * sin(f * 1.3)), 0, rad(-13 - 0.35 * p.u)), UchoL = KAT(rad(-p.u + 4 * sin(f * 1.3 + 2)), 0, rad(13 + 0.35 * p.u)),
		ZrenicaP = zr, ZrenicaL = zr, BrewP = KAT(0, 0, rad(p.b)), BrewL = KAT(0, 0, rad(-p.b)),
		RamieP = KAT(rad(p.rp), 0, rad(p.bp)), RamieL = KAT(rad(p.rl), 0, rad(-p.bl)),
		LapaP = CF(0, -p.wp * RAMIE * skala, 0) * KAT(rad(p.dp), 0, 0), LapaL = CF(0, -p.wl * RAMIE * skala, 0) * KAT(rad(p.dl), 0, 0),
		UdoP = KAT(rad(p.up), 0, 0), UdoL = KAT(rad(p.ul), 0, 0),
		StopaP = KAT(rad(p.tp), 0, 0), StopaL = KAT(rad(p.tl), 0, 0),
		Ogon1 = KAT(rad(-p.o), rad(p.os + 7 * sin(f * 0.8)), 0), Ogon2 = KAT(rad(-p.o + 8 * sin(f * 0.8 - 0.8)), rad(p.os * 0.8), 0), Ogon3 = KAT(rad(-p.o + 12 * sin(f * 0.8 - 1.6)), rad(p.os * 0.8), 0),
	}
	local bylo = rz.wl
	rz:ustaw(cf, skala, q)
	self.lapy = skala * p.l
	for n, w in { P = p.wp, L = p.wl } do -- zero każdej siatki leży w stawie, więc rozciągnięte ramię rośnie od barku
		rozmiar(rz, "Ramie" .. n, skala * V3(1, 1 + w, 1))
		rozmiar(rz, "Lapa" .. n, self.lapy)
	end
	rozmiar(rz, "Ogon2", 0.93 * skala) -- człony ogona wchodzą w siebie, więc każdy jest odrobinę innej grubości
	rozmiar(rz, "Ogon3", 0.97 * skala)
	for _, n in { "OkoAP", "OkoAL", "OkoBP", "OkoBL", "ZrenicaP", "ZrenicaL" } do
		local x = rz.k[n]
		x.skala = nil
		x.m.Size = x.b * skala * V3(if n:sub(1, 1) == "Z" then p.zs else 1, pow, 1)
	end
	if not bylo then self.widok = nil end -- rzeźba zapaliła się cała
	self:_widok(if o and o.przod then "przod" elseif o and o.bok then "bok" else nil)
	if self.oczy ~= oczy or not bylo then -- rzeźba zapala wszystkie kości naraz, a oczy mają być jedne
		self.oczy = oczy
		self:swojeOczy()
	end
end
function B:swojeOczy() -- widać tylko oczy z ostatniego `ustaw` (oczy pożycza też motek w Strzal.luau)
	for _, n in { "OkoAL", "OkoAP", "OkoBL", "OkoBP" } do
		local jest = if self.oczy == "AB" then n == "OkoAL" or n == "OkoBP" else n:sub(4, 4) == self.oczy
		self.rz.k[n].m.Transparency = if jest then 0 else 1
	end
end
-- ŁAPA SIĘGA (po `ustaw`): ramię wyciąga się od barku do punktu `cel` (na boisku), poduszki przylegają do tego, czego kot dotyka; gora: dokąd patrzą palce; x: 0–1 ile z tego
function B:siegnij(n, cel, gora, x)
	local rz = self.rz
	if x <= 0 or not rz.wl then return end
	local r, l = rz.k["Ramie" .. n], rz.k["Lapa" .. n]
	local s = r.cf.Position
	local d = cel - s
	local dl = d.Magnitude
	if dl < 0.1 then return end
	d /= dl
	local g = gora - d * gora:Dot(d)
	if g.Magnitude < 0.05 then return end
	g = g.Unit
	local obr = CFrame.fromMatrix(Vector3.zero, d:Cross(g), -d, -g)
	local dlugosc = max(0.35 * RAMIE * rz.skala, dl - LAPA * self.lapy)
	local a, b = CF(s) * obr, CF(s + d * dlugosc) * obr
	local w = dlugosc / (RAMIE * rz.skala)
	if x < 1 then
		w = r.m.Size.Y / (r.b.Y * rz.skala) * (1 - x) + w * x
		a, b = r.cf:Lerp(a, x), l.cf:Lerp(b, x)
	end
	r.cf, l.cf = a, b
	rozmiar(rz, "Ramie" .. n, rz.skala * V3(1, w, 1))
	for k, c in { ["Ramie" .. n] = a, ["Lapa" .. n] = b } do
		L.stan(rz.k[k].m, c)
		L.stan(rz.k[k .. "Zarys"].m, c)
	end
end
function B:kosc(n) return self.rz.k[n].cf end -- gdzie jest kość (na boisku), po `ustaw`
local GLOWA = V3(0, 19, -12) * Dane.krok - STAW.Glowa -- środek głowy od jej stawu
function B:glowa() return self:kosc("Glowa") * (GLOWA * self.rz.skala) end
return B
