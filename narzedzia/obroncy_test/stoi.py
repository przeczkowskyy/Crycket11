#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pilnuje, żeby obrońcy nigdzie nie zamarzali (Paweł 27.12.2026: „czasem obrońcy się zamrażają i nie biegną do gracza”). Prawdziwa logika z zrodla/klient/Obroncy.luau, bez Studio, kilkanaście sekund.

python -B narzedzia/obroncy_test/stoi.py [inny plik Obroncy.luau]
  1. gdziekolwiek na boisku gracz stoi albo drepcze z piłką, także obok bramki i w rogu, ktoś mu ją odbiera;
  2. gdy piłki nie wolno jeszcze zabrać (`spokoj`), dobiegają i stają przed nim murem, ale nie atakują, a potem atakują;
  3. nikt, kto może biec, nie stoi dłużej niż sekundę, także bez piłki u gracza;
  4. obrońca stojący po jednej stronie bramki dociera do gracza po drugiej i nikt nie wchodzi na pole bramkarza.
"""
import os, subprocess, sys, tempfile
sys.stdout.reconfigure(encoding="utf-8")
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau  # noqa: E402
ZR = os.path.join(os.path.dirname(os.path.dirname(TU)), "zrodla")

TEST = r'''
local sqrt, sin, cos, pi = math.sqrt, math.sin, math.cos, math.pi
local function dal(x, z) return sqrt(x * x + z * z) end
local BLEDY, ILE = {}, 0
local function zle(co) ILE += 1 if #BLEDY < 25 then table.insert(BLEDY, co) end end
local DT = 1 / 60
local WOLNO = { patrol = true, goni = true, zachodzi = true } -- w tych stanach obrońca ma się ruszać
local function losy(ziarno)
	local r = ziarno * 7919 + 17
	return function() r = (r * 1103515245 + 12345) % 2147483648 return r / 2147483648 end
end
-- pilnuje ruchu: w każdej sekundzie, w której ktoś przez cały czas mógł biec, przebiega co najmniej pół studa
local function straznik(u, opis)
	local s = {}
	for i, k in u.koty do s[i] = { x = k.x, z = k.z, droga = 0, t = 0 } end
	return function()
		for i, k in u.koty do
			local q = s[i]
			if WOLNO[k.stan] then
				q.droga += dal(k.x - q.x, k.z - q.z)
				q.t += DT
				if q.t >= 1 then
					if q.droga < 0.5 then zle(("%s: obrońca %d stoi jak zamrożony (%s, x %.1f z %.1f)"):format(opis, i, k.stan, k.x, k.z)) end
					q.t, q.droga = 0, 0
				end
			else
				q.t, q.droga = 0, 0
			end
			q.x, q.z = k.x, k.z
			if k.x ~= k.x or k.z ~= k.z then zle(opis .. ": pozycja nie jest liczbą") end
			if k.z < -27 and math.abs(k.x) < 11.2 then zle(("%s: obrońca %d na polu bramkarza (x %.1f z %.1f)"):format(opis, i, k.x, k.z)) end
		end
	end
end
-- gracz w miejscu (x, z), drepcze po kółku z prędkością `ruch`; → po ilu sekundach stracił piłkę
local function bieg(u, x, z, ruch, limit, opis, spokojDo)
	local t, kat = 0, 0
	local pilnuj = straznik(u, opis)
	while t < limit do
		t += DT
		local vx, vz = 0, 0
		if ruch > 0 then
			kat += ruch / 2 * DT
			vx, vz = cos(kat) * ruch, sin(kat) * ruch
			x, z = x + vx * DT, z + vz * DT
		end
		local d = math.max(1, dal(x, z))
		local spokoj = t < (spokojDo or 0)
		local co = u:krok(DT, x, z, vx, vz, x - x / d * 2, 0.9, z - z / d * 2, true, false, spokoj)
		pilnuj()
		if co and spokoj then zle(opis .. ": stracił piłkę, choć nie wolno jej było jeszcze zabrać") end
		if co then return t, x, z end
	end
	return nil, x, z
end
local najdluzej, gdzie = 0, ""
for _, S in K.STREFY do
	local limit = if S.obroncy == 1 then 16 else 9
	for _, z in { 73, 55, 30, 0, -14, -24, -27.6, -33.6 } do
		for _, x in { 0, 14, -26, 32 } do
			if z < -27.7 and math.abs(x) < 11.5 then continue end -- tam stoi bramkarz i gracz też nie wejdzie
			for _, ruch in { 0, 7 } do
				for ziarno = 1, 2 do
					local opis = ("%s x %d z %.0f %s"):format(S.id, x, z, if ruch > 0 then "drepcze" else "stoi")
					local t = bieg(O.logika(S.id, S.obroncy, losy(ziarno)), x, z, ruch, limit, opis)
					if not t then zle(opis .. (": przez %d s nikt nie odebrał piłki"):format(limit))
					elseif t > najdluzej then najdluzej, gdzie = t, opis end
				end
			end
		end
	end
	-- `spokoj`: strzelił i czeka na skill albo dopiero wrócił ze sceny
	for _, m in { { 0, 20 }, { -25, -33 }, { 28, 60 } } do
		local opis = ("%s spokój x %d z %d"):format(S.id, m[1], m[2])
		local u = O.logika(S.id, S.obroncy, losy(3))
		local t, x, z = bieg(u, m[1], m[2], 7, 6, opis, 6)
		for i, k in u.koty do
			local d = dal(k.x - x, k.z - z)
			if d > 20 then zle(("%s: obrońca %d po 6 s dalej %d studów od gracza"):format(opis, i, d)) end
		end
		if not bieg(u, m[1], m[2], 0, limit, opis .. " i potem") then zle(opis .. ": po spokoju nikt nie zaatakował") end
	end
	-- z jednej strony bramki na drugą
	local u = O.logika(S.id, S.obroncy, losy(5))
	for _, k in u.koty do k.x, k.z = -24 + 3 * k.nr, -32 end
	if not bieg(u, 24, -33, 0, limit, S.id .. " dookoła bramki") then zle(S.id .. ": zza bramki nie dotarł do gracza po drugiej stronie") end
	-- gracz bez piłki i sąsiednie pasy: chodzą po swoim
	u = O.logika(S.id, S.obroncy, losy(6))
	local pilnuj = straznik(u, S.id .. " patrol")
	for _ = 1, 12 / DT do
		if u:krok(DT, 0, 400, 0, 0, 0, 0.9, 62, false) then zle(S.id .. ": zabrał piłkę komuś, kto jej nie ma") end
		pilnuj()
	end
	-- wyjście z boiska: `wracaj` nie przestawia nikogo
	u = O.logika(S.id, S.obroncy, losy(7))
	bieg(u, 26, -33, 7, 4, S.id .. " przed wyjściem", 4)
	local byli = {}
	for i, k in u.koty do byli[i] = { k.x, k.z } end
	u:wracaj()
	for i, k in u.koty do if k.x ~= byli[i][1] or k.z ~= byli[i][2] or k.stan ~= "patrol" then zle(S.id .. ": wracaj przestawia obrońcę") end end
	pilnuj = straznik(u, S.id .. " powrót")
	for _ = 1, 8 / DT do u:krok(DT, 0, 400, 0, 0, 0, 0.9, 62, false) pilnuj() end
	for i, k in u.koty do if dal(k.x - k.dx, k.z - k.dz) > 14 then zle(("%s: obrońca %d nie wrócił na swoje miejsce (x %.0f z %.0f)"):format(S.id, i, k.x, k.z)) end end
end
for _, b in BLEDY do print("ŹLE " .. b) end
print(("Obrońcy: %d krain, najdłużej czekał na nich gracz %.1f s (%s)."):format(#K.STREFY, najdluzej, gdzie))
if ILE > 0 then error(("błędów: %d"):format(ILE), 0) end
print("WSZYSTKO DOBRZE")
'''


def main():
    cz = ["local Color3 = { fromRGB = function() return 0 end, fromHex = function() return 0 end, new = function() return 0 end }"]  # Katalog trzyma barwy, tu niepotrzebne
    for nazwa, plik in (("O", sys.argv[1] if len(sys.argv) > 1 else os.path.join(ZR, "klient", "Obroncy.luau")), ("K", os.path.join(ZR, "wspolne", "Katalog.luau"))):
        with open(plik, encoding="utf-8") as f:
            cz.append("local %s = (function()\n%s\nend)()" % (nazwa, "\n".join(l for l in f.read().split("\n") if not l.startswith("--!"))))
    cz.append(TEST)
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "stoi.luau")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(cz))
        r = subprocess.run([luau(), "-O2", p], capture_output=True, text=True, encoding="utf-8", timeout=300)
    print((r.stdout + r.stderr).strip())
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
