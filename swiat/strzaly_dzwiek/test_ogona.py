# -*- coding: utf-8 -*-
"""Czy w pojedynku słychać kawałek cudzego nagrania? Bez Studio.

    python -B swiat/strzaly_dzwiek/test_ogona.py [Dzwiek.luau]

Wszystkie tory leżą w jednym pliku, 0,4 s jeden za drugim. Test gra każdą parę strzał + obrona prawdziwym Dzwiek.luau na udawanych odtwarzaczach
(60 klatek na sekundę, udawany zegar) i co klatkę patrzy, które miejsce pliku słychać. Słychać wolno tylko tory tej pary.
Paweł 25.12.2026: przy Cardboard Titan było słychać okrzyk „Zero Hour”, bo tor Inkborn Dragon po swoim końcu grał dalej.
"""
import os
import pathlib
import subprocess
import sys
import tempfile

TU = pathlib.Path(__file__).resolve().parent
ZR = TU.parents[1] / "zrodla"
sys.path[:0] = [str(TU), str(TU.parents[1] / "narzedzia")]
from gdzie_luau import luau  # noqa: E402

sys.stdout.reconfigure(encoding="utf-8")
SWIAT = """
local ZEGAR, CZEKA, GRACZE = 0, {}, {}
local os = { clock = function() return ZEGAR end }
local task = { delay = function(za, f, ...) table.insert(CZEKA, { ZEGAR + za, f, { ... } }) end }
local TweenInfo = { new = function(czas, _, _, _, _, za) return { czas = czas, za = za or 0 } end }
local Enum = { EasingStyle = {}, EasingDirection = {} }
local function odtwarzacz()
	local d = { Volume = 0, PlaybackSpeed = 1, IsReady = true, od = nil, poz = 0 }
	local x = {}
	local function miejsce() return if d.od and ZEGAR > d.od then d.poz + (ZEGAR - d.od) * d.PlaybackSpeed else d.poz end
	return setmetatable(x, {
		__index = function(_, k)
			if k == "TimePosition" then return miejsce() elseif k == "IsPlaying" then return d.od ~= nil end
			if k == "Play" then return function(_, kiedy) d.od = kiedy or ZEGAR end end
			if k == "Stop" then return function() d.poz, d.od = miejsce(), nil end end
			return d[k]
		end,
		__newindex = function(_, k, w)
			if k == "TimePosition" then d.poz = w if d.od then d.od = math.max(d.od, ZEGAR) end else d[k] = w end
		end,
	})
end
local Instance = { new = function(klasa)
	if klasa ~= "AudioPlayer" then return {} end
	local x = odtwarzacz()
	table.insert(GRACZE, x)
	return x
end }
local ruchy = {}
local USLUGI = {
	SoundService = { GetMixerTime = function() return ZEGAR end },
	TweenService = { Create = function(_, x, info, cel)
		local r = { x = x, cel = cel.Volume, info = info }
		return { Play = function() r.od, r.z = ZEGAR + info.za, x.Volume ruchy[x] = r end, Cancel = function() if ruchy[x] == r then ruchy[x] = nil end end }
	end },
}
local game = { GetService = function(_, n) return USLUGI[n] end }
local function klatka(dt)
	ZEGAR += dt
	for x, r in ruchy do
		if ZEGAR < r.od then continue end
		local u = math.min(1, (ZEGAR - r.od) / r.info.czas)
		x.Volume = r.z + (r.cel - r.z) * u
		if u >= 1 then ruchy[x] = nil end
	end
	local teraz = CZEKA
	CZEKA = {}
	for _, c in teraz do if c[1] <= ZEGAR then c[2](table.unpack(c[3])) else table.insert(CZEKA, c) end end
end
"""
GLOWNA = """
local pary, zle = 0, 0
for _, a in ATAKI do for _, o in OBRONY do for _, gol in { false, true } do
	local T = TEMPO(CZAS(gol, a[2], o[2]))
	if T.SZYBKO then continue end
	pary += 1
	local wynik = if gol then "_Gol" else "_Obrona"
	local wolno = { [a[1] .. wynik] = true, [o[1] .. wynik] = true, miau = true, miau_br = true }
	local obce, slyszane = {}, {}
	local function sluchaj(g)
		for _, x in GRACZE do
			if x.Asset ~= NAGR or not x.IsPlaying or x.Volume < 0.02 then continue end
			for n, t in D.TORY do
				if x.TimePosition > t[1] + 0.02 and x.TimePosition < t[1] + t[2] then
					slyszane[n] = true
					if not wolno[n] then obce[n] = obce[n] or g end
				end
			end
		end
	end
	D.przygotuj(a[1], o[1], gol, T, 0.7)
	for _ = 1, 42 do klatka(1 / 60) sluchaj(-1) end
	local g = 0
	while g < T.KONIEC do D.graj(g) klatka(1 / 60) g += 1 / 60 sluchaj(g) end
	D.cisza()
	for _ = 1, 60 do klatka(1 / 60) g += 1 / 60 sluchaj(g) end
	for n in wolno do if n:sub(1, 4) ~= "miau" and D.TORY[n] and not slyszane[n] then zle += 1 print("ŹLE", a[1], o[1], wynik, "nie słychać toru " .. n) end end
	for n, kiedy in obce do zle += 1 print("ŹLE", a[1], o[1], wynik, string.format("w %.2f s słychać cudzy tor %s", kiedy, n)) end
end end end
print(string.format("pary: %d, błędów: %d", pary, zle))
print(if zle == 0 then "WSZYSTKO DOBRZE" else "SĄ BŁĘDY")
"""


def czyt(*p):
    return ZR.joinpath(*p).read_text(encoding="utf-8")


def main():
    dzwiek = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ZR / "klient" / "Dzwiek.luau"
    kl = czyt("pojedynek", "Wspolne", "Klocki.luau")
    kl = kl[kl.index("local function klucze("):]
    kl = kl[:kl.index("\nend\n") + 5]

    def styl(rodzaj, lista, plik):
        return "{ %s }" % ", ".join('{ "%s", %s }' % (i, str("PROSTY = true" in czyt("pojedynek", rodzaj, i, plik)).lower()) for i in lista)
    kod = (SWIAT + kl + "\nlocal KLOCKI = { klucze = klucze }\nlocal function CZAS(gol, pa, po)\nlocal script = { Parent = { Name = if gol then 'Gol' else 'Obrona', StylAtaku = { PROSTY = pa }, StylObrony = { PROSTY = po } } }\n"
           "local function require(x) return x end\n" + czyt("pojedynek", "Wspolne", "Czas.luau") + "\nend\nlocal function TEMPO(C)\nlocal script = { Parent = { Klocki = KLOCKI, Czas = C } }\nlocal function require(x) return x end\n"
           + czyt("pojedynek", "Wspolne", "Tempo.luau") + "\nend\nlocal D = (function()\n" + dzwiek.read_text(encoding="utf-8") + "\nend)()\nlocal NAGR = GRACZE[1].Asset\n"
           + "local ATAKI = %s\nlocal OBRONY = %s\n" % (styl("Ataki", ("dzwiek", "zycia", "smok", "czas", "klebek", "zwykly"), "StylAtaku.luau"), styl("Obrony", ("twierdza", "fala", "tytan", "zwykla"), "StylObrony.luau")) + GLOWNA)
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "ogon.luau")
        open(p, "w", encoding="utf-8", newline="\n").write(kod)
        r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=110)
    print((r.stdout + r.stderr).strip())
    sys.exit(0 if r.returncode == 0 and "WSZYSTKO DOBRZE" in r.stdout else 1)


if __name__ == "__main__":
    main()
