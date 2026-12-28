# -*- coding: utf-8 -*-
"""Czy trybuny klaszczą w takt muzyki? Bez Studio.

    python -B swiat/muzyka_gry/test_klaskania.py [Dzwiek.luau] [Muzyka.luau]

Prawdziwe Dzwiek.luau i Muzyka.luau w jednym udawanym świecie (odtwarzacze i zegar z swiat/strzaly_dzwiek/test_ogona.py). Co klatkę porównujemy, w którym miejscu taktu są klaskanie i muzyka:
klapnięcia nagrania wypadają co 0,5 s, szczyt najdalej 14 ms od siatki (zmierzone w crycket11_pojedynki2.ogg), a uderzenia muzyki 3–5 ms od swojej, więc równe miejsce w takcie znaczy równe klaśnięcie.
Sprawdzane: start w dowolnej chwili, dwa obroty pętli muzyki razem ze szwem, zacięte klatki, ściszenie pod strzał, muzyka wczytana w środku pętli, wyłączona w środku, inne tempo następnej krainy,
tempo zbyt odległe, a bez muzyki klaskanie takie samo jak dawniej i bez czekania. Głośność trybun nigdzie nie spada.
"""
import os
import pathlib
import subprocess
import sys
import tempfile

TU = pathlib.Path(__file__).resolve().parent
REPO = TU.parents[1]
sys.path[:0] = [str(REPO / "swiat" / "strzaly_dzwiek"), str(REPO / "narzedzia")]
import test_ogona as TO  # noqa: E402
from gdzie_luau import luau  # noqa: E402

sys.stdout.reconfigure(encoding="utf-8")
GLOWNA = """
local ile, zle = 0, 0
local function spr(tak, opis)
	ile += 1
	if not tak then
		zle += 1
		if zle <= 12 then print("ŹLE", opis) end
	end
end
math.randomseed(11)
local SEK = 1 / 60

-- wczytana: od razu; bez: gra bez podpiętego D.takt; numery: utwory krain
local function swiat(o)
	table.clear(GRACZE)
	table.clear(CZEKA)
	table.clear(ruchy)
	GOTOWE = true
	local w = { D = DZWIEK(), M = MUZYKA(), moc = 1, gdzie = "trawa" }
	w.POCZ, w.DL = w.D.TORY2.trybuny_doping[1], w.D.TORY2.trybuny_doping[2]
	GOTOWE = o.wczytana ~= false
	for n in w.M.NUMERY do w.M.NUMERY[n] = "" end -- prawdziwe numery po wgraniu nie mają tu znaczenia
	for n, x in o.numery or { boisko = "boisko" } do w.M.NUMERY[n] = x end
	for n, x in o.utwory or {} do w.M.UTWORY[n] = x end
	if not o.bez then w.D.takt = w.M.takt end
	w.M.wlacz(o.wlaczona ~= false)
	w.starty = {}
	local rusza = {} -- odtwarzacz → kiedy naprawdę zaczyna grać; do tej chwili tylko czeka
	ZAPIS = function(co, x, od, poz, szyb, _, numer)
		if co == "G" then rusza[x] = od end
		if co == "G" and numer == NAGR2 and poz >= w.D.TORY2.trybuny_tlo[1] and poz < w.POCZ - 0.01 then spr(szyb == 1, "gwar bez klaskania gra zwykłą szybkością") end
		if co == "G" and numer == NAGR2 and poz >= w.POCZ - 0.01 and poz < w.POCZ + w.DL then table.insert(w.starty, { od = od, poz = poz - w.POCZ, szyb = szyb, teraz = ZEGAR }) end
	end
	function w.muzyka() -- → miejsce w takcie 0–1, długość taktu
		local naj, x = 0.003, nil
		for _, g in GRACZE do if w.M.UTWORY[g.Asset] and g.IsPlaying and ZEGAR > rusza[g] and g.Volume > naj then naj, x = g.Volume, g end end
		if not x then return nil end
		local u = w.M.UTWORY[x.Asset]
		return x.TimePosition / (u.petla / u.taktow) % 1, u.petla / u.taktow
	end
	function w.klaskanie() -- → głośność razem, najgłośniejsze: miejsce w takcie 0–1 i szybkość
		local suma, naj, miejsce, szyb = 0, 0, nil, nil
		for _, g in GRACZE do
			local p = g.TimePosition - w.POCZ
			if g.Asset ~= NAGR2 or not g.IsPlaying or ZEGAR <= rusza[g] or g.Volume < 0.0005 or p < 0 or p > w.DL then continue end
			suma += g.Volume
			if g.Volume > naj then naj, miejsce, szyb = g.Volume, p / 2 % 1, g.PlaybackSpeed end
		end
		return suma, miejsce, szyb
	end
	function w.klatka(dt)
		klatka(dt)
		w.M.klatka(w.gdzie, w.cicho)
		w.D.doping(w.moc, dt)
	end
	function w.graj(sek, co)
		local do_ = ZEGAR + sek
		while ZEGAR < do_ do
			w.klatka(SEK)
			if co then co() end
		end
	end
	function w.rozjazd() -- o ile sekund klaskanie mija się z muzyką; nil: któregoś nie słychać
		local m, takt = w.muzyka()
		local v, k, szyb = w.klaskanie()
		if not m or not k then return nil end
		local d = (k - m) % 1
		return math.min(d, 1 - d) * takt, szyb, v
	end
	return w
end
local TAKT = MUZYKA().UTWORY.boisko
TAKT = TAKT.petla / TAKT.taktow
local SZYB = 2 / TAKT
spr(SZYB > 1.09 and SZYB < 1.11, "boisko ma 132 uderzenia na minutę, więc klaskanie przyspiesza 1,1 raza")

-- doping zaczyna się w dowolnej chwili muzyki i od pierwszej słyszalnej chwili idzie z nią w takt
local najgorzej = 0
for proba = 1, 24 do
	local w = swiat({})
	w.moc = 0
	w.graj(3 + 9 * math.random())
	w.moc = 1
	local od, slychac = ZEGAR, nil
	w.graj(20, function()
		local d, szyb = w.rozjazd()
		if d then
			slychac = slychac or ZEGAR - od
			najgorzej = math.max(najgorzej, d)
			spr(d < 0.006 and math.abs(szyb - SZYB) < 0.0002, ("start %d: %.0f ms obok taktu, szybkość %.4f"):format(proba, d * 1000, szyb))
		end
		if ZEGAR - od > 5 then spr(math.abs(w.klaskanie() - 0.3) < 0.004, ("start %d: głośność klaskania %.3f"):format(proba, w.klaskanie())) end
	end)
	spr(slychac and slychac < 0.4, "klaskanie nie czeka na takt, wchodzi w jego środku")
	spr(#w.starty >= 3 and #w.starty <= 4, ("start %d: przez 20 s ruszyło %d pętli"):format(proba, #w.starty))
	for i, s in w.starty do spr(if i == 1 then s.poz < 2 else s.poz < 0.001, ("pętla %d zaczyna od %.2f s"):format(i, s.poz)) end
end

-- dwa obroty muzyki ze szwem; klatki od 144 do 8 na sekundę, co setna zacięta do 0,3 s; strzał co jakiś czas ścisza muzykę
do
	local w = swiat({})
	w.graj(4)
	local do_, naj, dol = ZEGAR + 2 * w.M.UTWORY.boisko.petla + 10, 0, 1
	while ZEGAR < do_ do
		w.cicho = ZEGAR % 40 > 30
		w.klatka(if math.random() < 0.01 then 0.15 + 0.15 * math.random() else 1 / math.random(20, 144))
		local d, szyb = w.rozjazd()
		spr(d ~= nil, "muzyka i klaskanie grają cały czas")
		if d then
			naj = math.max(naj, d)
			spr(math.abs(szyb - SZYB) < 0.0002, "szybkość klaskania stoi")
		end
		dol = math.min(dol, (w.klaskanie()))
	end
	spr(naj < 0.006, ("długie granie: %.1f ms obok taktu"):format(naj * 1000))
	spr(dol > 0.29, ("długie granie: głośność klaskania spada do %.3f"):format(dol))
	print(("start w 24 chwilach: najdalej %.1f ms od taktu; %.0f s z zacinaniem i strzałami: %.1f ms, głośność nie mniejsza niż %.3f"):format(najgorzej * 1000, 2 * w.M.UTWORY.boisko.petla + 10, naj * 1000, dol))
end

-- bez muzyki: tak samo jak dawniej, od początku pętli, po 0,2 s, co 8 s i zwykłą szybkością
local function zwykle(o, opis)
	local w = swiat(o)
	w.graj(2)
	local t = w.starty[1]
	spr(t and math.abs(t.od - t.teraz - 0.2) < 1e-6 and t.poz < 1e-6, opis .. ": klaskanie rusza od razu, od początku")
	w.graj(38)
	for i, s in w.starty do
		spr(s.szyb == 1 and s.poz < 1e-6, opis .. ": zwykła szybkość")
		if i > 1 then spr(math.abs(s.od - w.starty[i - 1].od - (w.DL - 0.6)) < 1e-6, opis .. ": pętle jedna po drugiej") end
	end
	spr(#w.starty == 5 or #w.starty == 6, opis .. ": " .. #w.starty .. " pętli w 40 s")
end
zwykle({ bez = true }, "bez podpiętej muzyki")
zwykle({ wlaczona = false }, "muzyka wyłączona")
zwykle({ wczytana = false }, "muzyka się nie wczytała")
zwykle({ numery = {} }, "pusty numer")
zwykle({ utwory = { boisko = { petla = 96, taktow = 36 } } }, "tempo 90, zbyt odległe") -- 1 takt = 2,67 s
zwykle({ utwory = { boisko = { petla = 96, taktow = 64 } } }, "tempo 160, zbyt odległe")

-- muzyka wczytuje się dopiero w środku pętli: klaskanie przechodzi na jej rytm zwykle po sekundzie (gdy właśnie wchodzi następna pętla, po dwóch) i ani na chwilę nie cichnie
local czekanie = {}
for proba = 1, 40 do
	local w = swiat({ wczytana = false })
	w.graj(5 + 8 * math.random())
	GOTOWE = true
	for _, g in GRACZE do g.IsReady = true end
	local od, dol, zgrane = nil, 1, nil
	w.graj(16, function()
		dol = math.min(dol, (w.klaskanie()))
		local d, szyb = w.rozjazd()
		if d then
			od = od or ZEGAR
			if d < 0.006 and not zgrane then zgrane = ZEGAR - od end
			if ZEGAR - od > 2.2 then spr(d < 0.006 and math.abs(szyb - SZYB) < 0.0002, ("wczytana w środku %d: %.2f s później %.0f ms obok, szybkość %.3f"):format(proba, ZEGAR - od, d * 1000, szyb)) end
		end
	end)
	spr(od ~= nil and dol > 0.27, ("wczytana w środku %d: klaskanie cichnie do %.3f"):format(proba, dol))
	table.insert(czekanie, zgrane or 99)
end
table.sort(czekanie)
print(("muzyka wczytana w środku pętli: klaskanie w jej takcie po %.2f s (połowa prób), najdłużej po %.2f s"):format(czekanie[#czekanie // 2], czekanie[#czekanie]))

-- wyłączona w środku: ta pętla gra do końca, następna jest zwykła, bez dziury; włączona znowu: znów w takt
do
	local w = swiat({})
	w.graj(9)
	local ile_, dol = #w.starty, 1
	local function sluchaj() dol = math.min(dol, (w.klaskanie())) end
	local gra = w.starty[ile_]
	w.M.wlacz(false)
	w.graj(12, sluchaj)
	spr(#w.starty - ile_ >= 1 and #w.starty - ile_ <= 2 and w.starty[#w.starty].szyb == 1 and w.starty[#w.starty].poz < 1e-6, "po wyłączeniu muzyki następna pętla jest zwykła")
	spr(math.abs(w.starty[ile_ + 1].od - gra.od - (w.DL - 0.6 - gra.poz) / gra.szyb) < 1e-6, "po wyłączeniu muzyki pętla gra do końca")
	w.M.wlacz(true)
	w.graj(4, sluchaj)
	local d, szyb = w.rozjazd()
	spr(d and d < 0.006 and math.abs(szyb - SZYB) < 0.0002, "po włączeniu muzyki klaskanie wraca w takt")
	spr(dol > 0.27, ("wyłączanie: klaskanie cichnie do %.3f"):format(dol))
end

-- następna kraina ma inne tempo (126): klaskanie zmienia je razem z muzyką
do
	local inna = { petla = 48 * 4 * 60 / 126, taktow = 48 }
	local w = swiat({ numery = { boisko = "boisko", snieg = "snieg" }, utwory = { snieg = inna } })
	w.graj(10)
	w.gdzie = "snieg"
	local dol = 1
	w.graj(5, function() dol = math.min(dol, (w.klaskanie())) end)
	w.graj(30, function()
		local d, szyb = w.rozjazd()
		spr(d and d < 0.006 and math.abs(szyb - 126 / 120) < 0.0002, ("inne tempo: %.0f ms obok, szybkość %.3f"):format((d or 9) * 1000, szyb or 0))
		dol = math.min(dol, (w.klaskanie()))
	end)
	spr(dol > 0.27, ("inne tempo: klaskanie cichnie do %.3f"):format(dol))
end
print(("klaskanie w takt muzyki: sprawdzeń %d, błędów %d"):format(ile, zle))
print(if zle == 0 then "WSZYSTKO DOBRZE" else "SĄ BŁĘDY")
"""


def main():
    dzwiek = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else TO.ZR / "klient" / "Dzwiek.luau"
    muzyka = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else TO.ZR / "klient" / "Muzyka.luau"
    kod = (TO.SWIAT + "local NAGR2, GOTOWE = '%s', true\n" % TO.DRUGIE
           + "USLUGI.SoundService.FindFirstChild = function(_, n) return if n == 'OgranicznikGry' then {} else nil end\n"
           + "do\n\tlocal nowy = Instance.new\n\tInstance.new = function(klasa) -- odtwarzacz wczytuje się dopiero, gdy test pozwoli, i daje się usunąć\n\t\tlocal x = nowy(klasa)\n"
           + "\t\tif klasa == 'AudioPlayer' then\n\t\t\tx.IsReady = GOTOWE\n\t\t\tx.Destroy = function() table.remove(GRACZE, table.find(GRACZE, x)) end\n\t\tend\n\t\treturn x\n\tend\nend\n"
           + "local function DZWIEK()\n" + TO.modul(dzwiek, 2) + "\nend\nlocal function MUZYKA()\n" + muzyka.read_text(encoding="utf-8") + "\nend\n" + GLOWNA)
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "klaskanie.luau")
        open(p, "w", encoding="utf-8", newline="\n").write(kod)
        r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=400)
    print((r.stdout + r.stderr).strip())
    sys.exit(not (r.returncode == 0 and "WSZYSTKO DOBRZE" in r.stdout))


if __name__ == "__main__":
    main()
