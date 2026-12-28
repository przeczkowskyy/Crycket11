--!native
--!optimize 2
-- Własne gesty sześciu zwierzaków z ROYAL ORB, gdy siedzą już na tronie (KulaKrola.luau). Czysta funkcja czasu gestu u; przed gestem (u < 0) zwierzak zwyczajnie stoi.
--   G.poza(id, u, t) → { cf = przesunięcie i obrót całości (przód zwierzaka −Z), s = dane do z:ustaw, K = dodatkowe obroty kości, a = ich waga }
--   G.zegnij(z, K, a)   dokłada obroty kości po z:ustaw, dzieci jadą za rodzicem;   G.gniec(z, baza, g, sk)   zgniata cały model względem łap (g > 0 płasko, g < 0 wysoko)
-- Obrót X dodatni: głowa w górę, łapy do przodu i w górę. Z: skrzydło po prawej (x > 0) w górę przy dodatnim, po lewej przy ujemnym.
local L = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, max, min, abs = math.sin, math.cos, math.pi, math.max, math.min, math.abs
local gladko, udzial, sprezyscie, wyjscie = L.gladko, L.udzial, L.sprezyscie, L.wyjscie
local G = {}
G.TRWA = { panda = 1.35, pingwin = 1.45, wilk = 1.6, gryf = 1.5, pegaz = 1.6, kitsune = 1.4 }
G.CZUBEK = { -- gdzie na głowie siada korona (układ modelu) czy zwierzak ma własną, która ją zastępuje (nazwa kości), i ile razy większa ma być na jego głowie
	panda = { V3(0, 2.42, -0.10) }, pingwin = { V3(0, 2.5, -0.15), "OczyKorona" }, wilk = { V3(0, 2.90, -0.66), nil, 1.2 }, gryf = { V3(0, 2.55, -0.72), "OczyKorona" }, pegaz = { V3(0, 2.84, -0.66), nil, 1.05 }, kitsune = { V3(0, 2.42, -0.75), "OgonOrbita" },
}
local function garb(a, b, c, d, u) return gladko(a, b, u) * (1 - gladko(c, d, u)) end -- 0 → 1 → 0
local function cios(u, t0) return if u < t0 - 0.09 then 0 elseif u < t0 then udzial(t0 - 0.09, t0, u) ^ 2 else 1 - gladko(t0 + 0.02, t0 + 0.20, u) end -- szybki strzał, wolniejszy powrót
G.CIOSY = { 0.24, 0.46, 0.76 } -- panda: lewa, prawa, podbródkowy
G.WYCIE = 0.36 -- wilk: od kiedy wyje
G.KITA = function(i) return 0.10 + 0.10 * (i - 1) end -- kitsune: kiedy otwiera się i-ty ogon

local POZY = {
	panda = function(u) -- garda, lewa, prawa, podbródkowy z wyskokiem, rękawice w górę
		local garda = garb(0, 0.14, 0.62, 0.74, u)
		local a, b, c = cios(u, 0.24), cios(u, 0.46), cios(u, 0.76)
		local koniec = gladko(0.98, 1.16, u)
		local hop = 4 * udzial(0.68, 0.98, u) * (1 - udzial(0.68, 0.98, u)) * 0.5 -- wyżej uszy wychodziłyby za górny brzeg ekranu
		local przysiad = garb(0.58, 0.67, 0.69, 0.74, u)
		return CF(0, hop, -0.10 * (a + b)) * KAT(0.10 * c, -0.42 * a + 0.42 * b, 0), { zgniot = 0.35 * garda + 0.8 * przysiad, radosc = koniec }, {
			RekaL = CF(0.18 * a, 0.10 * a, -0.62 * a) * KAT(1.15 * garda * (1 - a) + 1.55 * a, 0, 0.30 * garda),
			RekaP = CF(-0.18 * b, 0.10 * b + 0.45 * c, -0.62 * b - 0.35 * c) * KAT(1.15 * garda * (1 - b) + 1.55 * b + 2.5 * c, 0, -0.30 * garda),
			Glowa = KAT(-0.10 * garda + 0.25 * c, 0.30 * a - 0.30 * b, 0),
		}
	end,
	pingwin = function(u) -- obrót, peleryna faluje szeroko, potem głęboki królewski ukłon i skinienie
		local x = udzial(0.04, 0.62, u)
		local obr = 2 * pi * (x * x * (3 - 2 * x))
		local wir = sin(pi * x)
		local uklon = garb(0.64, 0.84, 1.10, 1.32, u)
		return CF(0, 0.16 * wir, 0) * KAT(0, obr, 0) * KAT(-0.42 * uklon, 0, 0), { radosc = 0.5 * wir }, {
			OgonPlaszcz = KAT(-1.15 * wir - 0.35 * uklon, 0, 0.12 * sin(u * 16) * wir),
			RekaL = KAT(0.3 * wir, 0, -0.85 * wir - 1.10 * uklon),
			RekaP = KAT(1.35 * uklon, -0.75 * uklon, 0.85 * wir),
			Glowa = KAT(-0.45 * uklon, 0, 0),
			OczyKorona = CF(0, 0.16 * garb(1.18, 1.26, 1.28, 1.40, u), 0), -- korona podskakuje, gdy się prostuje
		}
	end,
	wilk = function(u) -- skulony nabiera powietrza, potem łeb do księżyca i długie wycie
		local nab = garb(0, 0.20, 0.26, 0.38, u)
		local wyj = garb(0.28, 0.44, 1.28, 1.52, u)
		local drz = 0.03 * sin(u * 34) * wyj
		return CF(0, 0.12 * wyj, 0.10 * wyj) * KAT(0.16 * wyj - 0.08 * nab, 0, 0), { zgniot = 0.55 * nab }, { -- pysk w górę tylko tyle, żeby oczy zostały widoczne
			Glowa = CF(0, 0.05 * wyj, 0.10 * wyj) * KAT(0.52 * wyj - 0.45 * nab + drz, 0, 0),
			UchoL = KAT(-0.55 * wyj, 0, 0.20 * wyj), UchoP = KAT(-0.55 * wyj, 0, -0.20 * wyj),
			Ogon = KAT(-0.10 * nab + 0.22 * wyj, 0, 0), NogaL1 = KAT(-0.20 * wyj, 0, 0), NogaP1 = KAT(-0.20 * wyj, 0, 0),
		}
	end,
	gryf = function(u) -- skrzydła na całą szerokość, dwa potężne uderzenia i krzyk
		local roz = garb(0, 0.22, 1.20, 1.46, u)
		local mach = sin((u - 0.30) * 11) * garb(0.28, 0.36, 0.86, 1.0, u)
		local krzyk = garb(0.10, 0.26, 0.92, 1.14, u)
		return CF(0, 0.22 * max(0, mach), 0) * KAT(0.10 * krzyk, 0, 0), { zgniot = 0.3 * garb(-0.02, 0.05, 0.08, 0.2, u) }, {
			SkrzL = KAT(0, -0.25 * roz, -(0.55 * roz + 0.55 * mach)), SkrzP = KAT(0, 0.25 * roz, 0.55 * roz + 0.55 * mach),
			Glowa = KAT(0.42 * krzyk + 0.04 * sin(u * 40) * krzyk, 0, 0), Ogon = KAT(0.3 * krzyk, 0, 0),
		}
	end,
	pegaz = function(u) -- staje dęba w blasku, skrzydła szeroko, miękko opada
		local deba = garb(0.02, 0.34, 0.86, 1.14, u)
		local skrz = garb(-0.1, 0.24, 1.24, 1.56, u)
		local fala = 0.14 * sin(u * 7.5) * skrz
		return CF(0, 0, 0.75) * KAT(0.46 * deba, 0, 0) * CF(0, 0, -0.75), {}, {
			SkrzL = KAT(0, -0.30 * skrz, -(0.50 * skrz + fala)), SkrzP = KAT(0, 0.30 * skrz, 0.50 * skrz + fala),
			NogaL1 = KAT((0.95 + 0.35 * sin(u * 15)) * deba, 0, 0), NogaP1 = KAT((0.95 - 0.35 * sin(u * 15)) * deba, 0, 0),
			Glowa = KAT(-0.18 * deba, 0, 0), Ogon = KAT(-0.3 * deba, 0, 0),
		}
	end,
	kitsune = function(u) -- ogony (do lądowania złożone) otwierają się po kolei, a na końcu powolne spojrzenie z ukosa
		local K = {}
		for i = 1, 7 do
			local x = sprezyscie(udzial(G.KITA(i), G.KITA(i) + 0.34, u))
			local kat = math.rad(({ 74, 54, 26, 0, -26, -54, -74 })[i])
			K["Ogon" .. i] = KAT(0, 0, kat * (1 - x))
		end
		local patrz = garb(0.70, 0.90, 1.18, 1.40, u)
		K.Glowa = KAT(-0.10 * patrz, 0.12 * patrz, 0.20 * patrz)
		return CF(0, 0.05 * garb(0, 0.2, 0.7, 0.9, u), 0), {}, K
	end,
}
function G.poza(id, u, t)
	local f = POZY[id]
	if not f then return CFrame.identity, { radosc = garb(0, 0.2, 0.9, 1.2, u) }, nil end
	return f(if id == "kitsune" then u else max(-0.02, u))
end

-- jak w Otwieranie.luau: dodatkowe obroty kości po zwykłym ustawieniu, dzieci jadą za rodzicem
local kosci = {}
function G.zegnij(z, K, a)
	local w, k = z.w, z.k
	table.clear(kosci)
	local n = kosci
	if K.Glowa then n.Glowa = w.Glowa * CFrame.identity:Lerp(K.Glowa.Rotation + K.Glowa.Position * k, a) end
	for _, c in z.kosci do
		local r, d = n[c.r], K[c.n]
		if not r and not d then continue end
		local x = if r then r * (w[c.r]:Inverse() * w[c.n]) else w[c.n]
		if d then x *= CFrame.identity:Lerp(d.Rotation + d.Position * k, a) end
		n[c.n] = x
	end
	for i, c in z.cz do
		local x = n[c.kosc]
		if x then
			z.cf[i] = x
			z.m[i].CFrame = x
		end
	end
	return n.Glowa
end
function G.gniec(z, baza, g, sk)
	local v = V3(1 + 0.42 * g, 1 - g, 1 + 0.42 * g) * sk
	local inv = baza:Inverse()
	for i, m in z.m do
		local r = inv * z.cf[i]
		m.CFrame = baza * CF(r.Position * v) * r.Rotation
		m.Size = z.cz[i].b * (if z.oczy and table.find(z.oczy, i) then V3(v.X, v.Y * z.mrug, v.Z) else v) * z.k
	end
end
function G.wyprostuj(z) -- po zgniataniu: zwykłe rozmiary
	local k = z.k
	z.r = nil
	z:rozmiar(k)
end
return G
