# -*- coding: utf-8 -*-
"""Czy w pojedynku słychać kawałek cudzego nagrania? Bez Studio.

    python -B swiat/strzaly_dzwiek/test_ogona.py [Dzwiek.luau]

Wszystkie tory leżą w trzech plikach, 0,4 s jeden za drugim. Test gra każdą parę strzał + obrona prawdziwym Dzwiek.luau na udawanych odtwarzaczach
(60 klatek na sekundę, udawany zegar) i co klatkę patrzy, które miejsce pliku słychać. Słychać wolno tylko tory tej pary i trybuny.
Paweł 25.12.2026: przy Cardboard Titan było słychać okrzyk „Zero Hour”, bo tor Inkborn Dragon po swoim końcu grał dalej.
Potem to samo bez trzeciego nagrania i bez obu nowszych (tak jest w grze, dopóki nie są wgrane): nie może grać nic z nich ani nic paść.
Na koniec krótkie dźwięki: każda nazwa z kapsuły, notatnika i trybun coś gra; otwarcie kapsuły brzmi tak samo dla każdej klasy; pętle trybun grają bez dziur; mrok je ucisza.
"""
import os
import pathlib
import re
import subprocess
import sys
import tempfile

TU = pathlib.Path(__file__).resolve().parent
ZR = TU.parents[1] / "zrodla"
DRUGIE, TRZECIE = "rbxassetid://drugie", "rbxassetid://trzecie"  # udawane numery nowszych nagrań
ATAKI, OBRONY = (sorted(p.parent.name for p in (ZR / "pojedynek" / r).glob("*/" + s)) for r, s in (("Ataki", "StylAtaku.luau"), ("Obrony", "StylObrony.luau")))
sys.path[:0] = [str(TU), str(TU.parents[1] / "narzedzia")]
from gdzie_luau import luau  # noqa: E402

sys.stdout.reconfigure(encoding="utf-8")
SWIAT = """
local ZEGAR, CZEKA, GRACZE = 0, {}, {}
local ZAPIS = nil -- function(co, odtwarzacz, …): test i odsluch.py słuchają tu, co i kiedy rusza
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
			if k == "Play" then return function(_, kiedy)
				d.od = kiedy or ZEGAR
				if ZAPIS then ZAPIS("G", x, d.od, d.poz, d.PlaybackSpeed, d.Volume, d.Asset) end
			end end
			if k == "Stop" then return function()
				d.poz, d.od = miejsce(), nil
				if ZAPIS then ZAPIS("K", x, ZEGAR) end
			end end
			return d[k]
		end,
		__newindex = function(_, k, w)
			if k == "TimePosition" then d.poz = w if d.od then d.od = math.max(d.od, ZEGAR) end else d[k] = w end
			if ZAPIS and k == "Volume" then ZAPIS("V", x, ZEGAR, w) end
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
			local tory = if x.Asset == NAGR then D.TORY elseif x.Asset == NAGR2 then D.TORY2 elseif x.Asset == NAGR3 then D.TORY3 else nil
			if not tory or not x.IsPlaying or x.Volume < 0.02 then continue end
			for n, t in tory do
				if x.TimePosition > t[1] + 0.02 and x.TimePosition < t[1] + t[2] then
					slyszane[n] = true
					if not wolno[n] and n:sub(1, 8) ~= "trybuny_" then obce[n] = obce[n] or g end
				end
			end
		end
	end
	D.przygotuj(a[1], o[1], gol, T, 0.7)
	for _ = 1, 42 do klatka(1 / 60) sluchaj(-1) end
	local g = 0
	local krzyk = { { T.LOT[1] - 0.5, "cisza" }, { T.NAPIS, if gol then "gol" else "jek" }, { T.NAPIS + 1, "impuls" } } -- trybuny tak, jak woła je gra
	while g < T.KONIEC do
		D.graj(g)
		D.doping(if krzyk[1] and #krzyk == 2 then 0.8 else 0.4, 1 / 60)
		if krzyk[1] and g >= krzyk[1][1] then D.trybuny(krzyk[1][2], 1) table.remove(krzyk, 1) end
		klatka(1 / 60)
		g += 1 / 60
		sluchaj(g)
	end
	D.doping(nil)
	D.cisza()
	for _ = 1, 60 do klatka(1 / 60) g += 1 / 60 sluchaj(g) end
	for n in wolno do if n:sub(1, 4) ~= "miau" and (D.TORY[n] or MA2 and D.TORY2[n] or MA3 and D.TORY3[n]) and not slyszane[n] then zle += 1 print("ŹLE", a[1], o[1], wynik, "nie słychać toru " .. n) end end
	if MA2 ~= (slyszane.trybuny_tlo == true) or MA2 ~= (slyszane[if gol then "trybuny_gol" else "trybuny_jek"] == true) then zle += 1 print("ŹLE", a[1], o[1], wynik, "trybuny") end
	for n, kiedy in obce do zle += 1 print("ŹLE", a[1], o[1], wynik, string.format("w %.2f s słychać cudzy tor %s", kiedy, n)) end
end end end
for _ = 1, 120 do klatka(1 / 60) end

-- krótkie dźwięki: każda nazwa coś gra, dla każdej klasy
local log = {}
ZAPIS = function(co, x, od, poz, szyb, sila, numer) if co == "G" then table.insert(log, string.format("%s %.3f %.3f %.3f %.3f", tostring(numer), od - ZEGAR, poz, szyb, sila)) end end
local function slad(f, ...)
	table.clear(log)
	f(...)
	local s = table.concat(log, "; ")
	for _ = 1, 270 do klatka(1 / 60) end -- wszystko wybrzmiewa i odtwarzacze się zwalniają
	return s
end
local function sprawdz(tak, opis) if not tak then zle += 1 print("ŹLE", opis) end end
for _, q in NAZWY do
	for k = 1, 8 do sprawdz(#slad(D[q[1]], q[2], if q[2] == "popis" then q[3] else k, 1) > 0 or q[2] == "zarowki" or (q[1] == "notatnik" and q[2] == "cisza") or (q[2] == "awans" and k == 1), q[1] .. " " .. q[2] .. " " .. (q[3] or k) .. ": nic nie gra") end
end
-- do lądowania zwierzaka tylko awans i mrok wolno zależeć od klasy
for _, co in { "cisza", "otwarcie", "ladowanie", "rzut" } do
	local wzor = nil
	for k = 1, 8 do
		math.randomseed(1)
		local s = slad(D.kapsula, co, k):gsub("%d+", function(n) return n end)
		wzor = wzor or s
		sprawdz(s == wzor, co .. " zdradza klasę " .. k)
	end
end
-- DIVINE i SECRET brzmią inaczej niż MYTHIC; z trzecim nagraniem mają własne fanfary, bez niego przerobioną
for _, f in { { D.kapsula, "awans" }, { D.notatnik, "wybuch" } } do
	local a, b, c = slad(f[1], f[2], 6), slad(f[1], f[2], 7), slad(f[1], f[2], 8)
	sprawdz(a ~= b and b ~= c and a ~= c, f[2] .. ": klasy 6, 7 i 8 brzmią tak samo")
	sprawdz((b:find(NAGR3, 1, true) ~= nil) == MA3 and (c:find(NAGR3, 1, true) ~= nil) == MA3, f[2] .. ": DIVINE i SECRET nie z trzeciego nagrania")
end
-- pętle trybun: przez 40 s suma głośności stoi, a żadna nie wychodzi poza swój kawałek pliku; mrok je gasi, a bez wołania milkną same
if MA2 then
	local function pietro(n)
		local t, ile = D.TORY2[n], 0
		for _, x in GRACZE do if x.Asset == NAGR2 and x.IsPlaying and x.TimePosition >= t[1] - 0.001 and x.TimePosition <= t[1] + t[2] then ile += x.Volume end end
		return ile
	end
	local naj, min_ = 0, 9
	for i = 1, 2400 do
		D.doping(1, 1 / 60)
		klatka(1 / 60)
		if i > 240 then for _, n in { "trybuny_tlo", "trybuny_doping" } do naj, min_ = math.max(naj, pietro(n)), math.min(min_, pietro(n)) end end
	end
	sprawdz(min_ > 0.18 and naj < 0.33, string.format("pętle trybun: głośność od %.3f do %.3f", min_, naj))
	D.kapsula("mrok")
	for _ = 1, 40 do D.doping(1, 1 / 60) klatka(1 / 60) end
	sprawdz(pietro("trybuny_tlo") + pietro("trybuny_doping") < 0.03, "mrok nie ucisza trybun")
	for _ = 1, 120 do klatka(1 / 60) end
	sprawdz(pietro("trybuny_tlo") + pietro("trybuny_doping") == 0, "trybuny nie milkną, gdy nikt ich nie woła")
end
print(string.format("%s: par %d, nazw krótkich %d, błędów %d", if MA3 then "trzy nagrania" elseif MA2 then "bez trzeciego nagrania" else "samo pierwsze nagranie", pary, #NAZWY, zle))
print(if zle == 0 then "WSZYSTKO DOBRZE" else "SĄ BŁĘDY")
"""


def czyt(*p):
    return ZR.joinpath(*p).read_text(encoding="utf-8")


def modul(dzwiek, ile):
    """Dzwiek.luau z udawanymi numerami nowszych nagrań; ile: 3 wszystkie, 2 bez trzeciego, 1 samo pierwsze."""
    t = pathlib.Path(dzwiek).read_text(encoding="utf-8")
    for nr, numer in ((2, DRUGIE), (3, TRZECIE)):
        t, razy = re.subn(rf'(?m)^local NAGRANIE{nr} = "[^"]*"', f'local NAGRANIE{nr} = "{numer if ile >= nr else ""}"', t)
        if razy != 1:
            sys.exit(f"W Dzwiek.luau nie ma stałej NAGRANIE{nr}")
    return t


def nazwy():
    """Każda nazwa dźwięku, którą wołają kapsuła i notatnik (wzięta z ich kodu): [(funkcja, nazwa, gest popisu)]."""
    kapsula = re.search(r"local function chwile\(s\).*?\n\ttable\.sort", czyt("klient", "Otwieranie.luau"), re.S).group(0)
    popisy = re.search(r"\nlocal POPIS = \{.*?\n\}", czyt("klient", "Otwieranie.luau"), re.S).group(0)
    gesty = dict.fromkeys(re.findall(r'\{ [\d.]+, "(\w+)"', popisy))
    k = re.findall(r'daj\([^\n]*?, "(\w+)"', kapsula) + re.findall(r'\{ [A-Z][^{}"]*, "(\w+)" \}', kapsula) + ["tasma", "wynik"]
    ks = czyt("klient", "Interfejs", "Ksiega.luau") + czyt("klient", "Notatnik.luau")
    n = re.findall(r'self\.dzwiek\("(\w+)"', ks) + re.findall(r'self:_graj\("(\w+)"', ks) + re.findall(r'"(\w+)"', re.search(r"local ODGLOSY = \{([^}]*)\}", ks).group(1)) + re.findall(r'\{ (?:o\.|od\[|s\[|T\.|Z\b)[^{}"]*, "(\w+)", ', ks)
    return [("kapsula", x, None) for x in dict.fromkeys(k)] + [("kapsula", "popis", x) for x in gesty] + [("notatnik", x, None) for x in dict.fromkeys(n)]


def main():
    dzwiek = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ZR / "klient" / "Dzwiek.luau"
    kl = czyt("pojedynek", "Wspolne", "Klocki.luau")
    kl = kl[kl.index("local function klucze("):]
    kl = kl[:kl.index("\nend\n") + 5]

    def styl(rodzaj, lista, plik):
        return "{ %s }" % ", ".join('{ "%s", %s }' % (i, str("PROSTY = true" in czyt("pojedynek", rodzaj, i, plik)).lower()) for i in lista)
    zle = 0
    for ile in (3, 2, 1):
        kod = (SWIAT + kl + "\nlocal KLOCKI = { klucze = klucze }\nlocal function CZAS(gol, pa, po)\nlocal script = { Parent = { Name = if gol then 'Gol' else 'Obrona', StylAtaku = { PROSTY = pa }, StylObrony = { PROSTY = po } } }\n"
               "local function require(x) return x end\n" + czyt("pojedynek", "Wspolne", "Czas.luau") + "\nend\nlocal function TEMPO(C)\nlocal script = { Parent = { Klocki = KLOCKI, Czas = C } }\nlocal function require(x) return x end\n"
               + czyt("pojedynek", "Wspolne", "Tempo.luau") + "\nend\nlocal D = (function()\n" + modul(dzwiek, ile) + "\nend)()\nlocal NAGR, NAGR2, NAGR3, MA2, MA3 = GRACZE[1].Asset, '%s', '%s', %s, %s\n" % (DRUGIE, TRZECIE, str(ile >= 2).lower(), str(ile >= 3).lower())
               + "local ATAKI = %s\nlocal OBRONY = %s\n" % (styl("Ataki", ATAKI, "StylAtaku.luau"), styl("Obrony", OBRONY, "StylObrony.luau"))
               + "local NAZWY = { %s }\n" % ", ".join('{ "%s", "%s"%s }' % (f, x, f', "{g}"' if g else "") for f, x, g in nazwy()) + GLOWNA)
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "ogon.luau")
            open(p, "w", encoding="utf-8", newline="\n").write(kod)
            r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=110)
        print((r.stdout + r.stderr).strip())
        zle += not (r.returncode == 0 and "WSZYSTKO DOBRZE" in r.stdout)
    sys.exit(bool(zle))


if __name__ == "__main__":
    main()
