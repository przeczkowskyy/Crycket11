# -*- coding: utf-8 -*-
"""Podgląd placu startowego poza Studio, z tych samych kamer dla każdego wyglądu.
python -B narzedzia/podglad/podglad_placu.py <wynik.jpg> <kamera> … [--wzor mieszany|klocki|piksele|candy] [--wariant <folder>] [--roz 1600x740] [--kol 2] [--bez]
  kamera: nazwa z listy KAMERY albo x,y,z:x,y,z[:fov] (układ lobby); wynik: arkusz, a obok osobne pliki <wynik>_<kamera>.jpg w pełnym rozmiarze
  --wariant: folder z podmienionymi plikami (*.luau, atlas.png), żeby porównać pomysł bez ruszania źródeł gry; nowe pliki dochodzą jako nowe moduły
  --bez: bez boiska łąki w tle (szybciej). Kotek stoi zawsze w punkcie, na który patrzy kamera. Potrzebny node i program luau (narzedzia/bin)."""
import functools, os, re, shutil, subprocess, sys, tempfile, time
from PIL import Image
bieg = functools.partial(subprocess.run, creationflags=0x4000)  # niższy priorytet: ktoś może w tym czasie grać na tym komputerze
sys.stdout.reconfigure(encoding="utf-8")
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau
C11 = os.path.dirname(os.path.dirname(TU))
B, LUAU = os.path.join(C11, "zrodla"), luau()
ATLASY = {"mieszany": "C11AMix.png", "piksele": "C11APixel.png"}
KAMERY = {
    "start": "0,12,30:0,4.2,6:50",            # to widzi gracz zaraz po wejściu (na łąkę)
    "zagrody": "-12,12,10:-12,4.2,34:50",     # gracz przed zagrodą nr 3
    "notatniki": "42,12,6:42,4.2,-18:50",     # gracz przed sklepem z notatnikami i pomnikiem
    "sklepy": "-49,12,6:-49,4.2,-18:50",      # gracz przed butami i bramkami
    "blisko": "-22,5,27:-12,4,43:50",         # z bliska: brama, płot, latarnia, trawa
    "pomnik": "52,10,-9:59.5,11,-30:50",      # rzeźba kota z bliska
    "zlaki": "0,12,-98:0,4.2,-74:50",         # z łąki na plac: czy z daleka się nie mieni
    "gora": "0,64,98:0,0,2:55",               # całość z góry
}
a = sys.argv[1:]
if len(a) < 2: sys.exit(__doc__)
op = {"--roz": "1600x740", "--kol": "2", "--wzor": "mieszany", "--wariant": ""}
bez = "--bez" in a
if bez: a.remove("--bez")
for k in list(op):
    if k in a:
        i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
roz, kol, wzor = tuple(map(int, op["--roz"].split("x"))), int(op["--kol"]), op["--wzor"]
wy, kam, fol = os.path.abspath(a[0]), a[1:], op["--wariant"] and os.path.abspath(op["--wariant"])
if not kam: sys.exit(__doc__)
tmp = tempfile.mkdtemp(prefix="c11_plac_")
def czytaj(p): return open(os.path.join(B, p), encoding="utf-8").read()
def latka(t): # atrapa silnika dostaje UV i Vector2
    def z(a, b):
        nonlocal t
        assert a in t, a
        t = t.replace(a, b, 1)
    z("local EM = {}", """local V2M = {}
V2M.__div = function(a, b) return setmetatable({ X = a.X / b, Y = a.Y / b }, V2M) end
V2M.__add = function(a, b) return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y }, V2M) end
V2M.__mul = function(a, b) if type(a) == "number" then a, b = b, a end return setmetatable({ X = a.X * b, Y = a.Y * b }, V2M) end
local Vector2 = { new = function(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, V2M) end }
local ContentProvider = {}
local EM = {}""")
    z("k = {}, t = {}, f = {} }", "k = {}, t = {}, f = {}, u = {}, fu = {} }")
    z("\t\t\telse -i", """\t\t\telseif co == "MeshAttribute.UV" then (function() table.insert(self.u, v) return 1e7 + #self.u end)()
\t\t\telse -i""")
    z("if #k == 0 or k[1][1] < 0 then return end", "if #k == 0 or k[1][1] < 0 then return end\n\tif k[1][1] > 1e7 then for i, nr in f do self.fu[nr] = { k[i][1] - 1e7, k[i][2] - 1e7, k[i][3] - 1e7 } end return end")
    z("\tlocal t = {}\n\tfor i, f in em.t do", "\tlocal t, uu = {}, {}\n\tfor i, f in em.t do")
    z("k[1] - 1, k[2] - 1, k[3] - 1))\n", "k[1] - 1, k[2] - 1, k[3] - 1))\n\t\t\tlocal fu = em.fu[i]\n\t\t\tif fu then local a, b, c = em.u[fu[1]], em.u[fu[2]], em.u[fu[3]] table.insert(uu, (\"%.6f %.6f %.6f %.6f %.6f %.6f\"):format(a.X, a.Y, b.X, b.Y, c.X, c.Y)) end\n")
    z('print(("M|%d|%.4f %.4f %.4f|%s|%s|%s"):format(', 'print(("M|%d|%.4f %.4f %.4f|%s|%s|%s|%s"):format(')
    z('table.concat(k, " ")))', 'table.concat(k, " "), table.concat(uu, " ")))')
    return t
out = [latka(open(os.path.join(TU, "rbx.luau"), encoding="utf-8").read()),
 'local MOD, WCZ = {}, {}\nlocal require\nlocal KORZEN = setmetatable({ Name = "K" }, { __index = function(_, k) return { _mod = k } end })',
 'function require(m) local n = m._mod if WCZ[n] == nil then assert(MOD[n], "brak modułu " .. tostring(n)) WCZ[n] = MOD[n]({ Parent = KORZEN, Name = n }) end return WCZ[n] end']
def dodaj(nazwa, zr, nowe=False):
    s = "\n".join(l for l in zr.split("\n") if not l.startswith(("local Wspolne =", "local Strefy =")))
    s = re.sub(r'script\.Parent:WaitForChild\("(\w+)"\):WaitForChild\("(\w+)"\)', r'{ _mod = "\2" }', s)
    s = re.sub(r'RS:WaitForChild\("Pojedynek"\)(?::WaitForChild\("\w+"\))*:WaitForChild\("(\w+)"\)', r'{ _mod = "\1" }', s)
    if nowe: s = re.sub(r'script\.Parent(?::WaitForChild\("Klocki"\)|\.Klocki\b)', '{ _mod = "KlockiNowe" }', s)  # obok leży też Klocki z pojedynku
    s = re.sub(r'(?:Wspolne|Strefy):(?:WaitForChild|FindFirstChild)\(("?\w+"?)(?:, \d+)?\)', r"{ _mod = \1 }", s)
    s = re.sub(r'script\.Parent:WaitForChild\("(\w+)"\)', r'{ _mod = "\1" }', s)
    s = s.replace("script.Parent.Parent.", "script.Parent.").replace('game:GetService("ReplicatedStorage")', "nil")
    out.append('MOD["%s"] = function(script)\n%s\nend' % (nazwa, s))
dodaj("Klocki", czytaj("pojedynek/Wspolne/Klocki.luau")); dodaj("Siatki", czytaj("pojedynek/Wspolne/Siatki.luau"))
for n in ("BoiskoDane", "LobbyDane", "Swiat", "Postac", "Strefy/Bryly", "Strefy/Ozdoby", "Strefy/Korytarz"): dodaj(n.split("/")[-1], czytaj("wspolne/" + n + ".luau"))
dodaj("Bramka", czytaj("pojedynek/Wspolne/Bramka.luau"))
for n in ("Katalog", "Liczby", "Strefy/trawa", "Boisko", "Lobby"): dodaj(n.split("/")[-1], czytaj("wspolne/" + n + ".luau"))
dodaj("DaneKota", czytaj("pojedynek/Ataki/zwykly/DaneKota.luau"))
moje = {}
if fol:
    for f in sorted(os.listdir(fol)):
        if f.endswith(".luau"): moje[f[:-5]] = open(os.path.join(fol, f), encoding="utf-8").read()
for n in ("Klocki", "PikseleAtlas", "Piksele", "Mieszanka", "MieszankaAtlas", "LobbyKlocki", "LobbyPiksele", "LobbyMieszany"): moje.setdefault(n, czytaj("wspolne/" + n + ".luau"))
for n, t in moje.items(): dodaj("KlockiNowe" if n == "Klocki" else n, t, True)
modul = {"klocki": "LobbyKlocki", "piksele": "LobbyPiksele", "candy": "Lobby", "mieszany": "LobbyMieszany"}[wzor]
cams = []
for c in kam:
    q = KAMERY.get(c, c).split(":")
    cams.append("{ Vector3.new(%s), Vector3.new(%s), %s }" % (q[0], q[1], q[2] if len(q) > 2 else "50"))
out.append('''
local Swiat, D, Postac = require({ _mod = "Swiat" }), require({ _mod = "LobbyDane" }), require({ _mod = "Postac" })
workspace.CurrentCamera.ViewportSize = { X = %d, Y = %d }
local t0 = os.clock()
local swiat = nowy("Folder")
if %s then
	local n0 = Swiat.niebo
	Swiat.niebo = function(z) return n0(math.min(z, -78)) end
end
local s = require({ _mod = "%s" }).nowe(swiat)
local czesci, naMapie = 0, 0
do
	local t = {}
	for _, p in s.kl.cz do
		czesci += 1
		local e = rawget(p, "_em")
		if e then t[p.Name] = t[p.Name] or { 0, 0 } t[p.Name][1] += 1 t[p.Name][2] += #e.em.t naMapie += #e.em.t else naMapie += 12 end
	end
	local l = {}
	for n, q in t do table.insert(l, { n, q[1], q[2] }) end
	table.sort(l, function(a, b) return a[3] > b[3] end)
	local o = {}
	for i = 1, math.min(#l, 30) do o[i] = l[i][1] .. " " .. l[i][2] .. "x = " .. l[i][3] end
	print(("ZBUDOWANE %%.1f s | części placu %%d | trójkąty placu na mapie %%d (limit rozsądku: 350 tys.)"):format(os.clock() - t0, czesci, naMapie))
	print("największe wzory (trójkąty razem): " .. table.concat(o, "; "))
end
if %s then
	local bo = require({ _mod = "Boisko" }).nowe(swiat, "trawa")
	bo:ustaw(1, 0)
end
s:mojaZagroda(3)
s:tabliczka(3, "PLAYER")
s:ustaw(1, 1 / 60, { gracz = D.START })
local dane = require({ _mod = "DaneKota" })
local kot = Postac.nowa({ kosci = dane.kosci, siatki = dane.siatki, barwy = dane.barwy }, swiat, false)
for i, q in { %s } do
	local C = Swiat.lobby()
	local patrz = (q[2] - q[1]) * Vector3.new(1, 0, 1)
	kot:ustaw(C * CFrame.lookAlong(Vector3.new(q[2].X, 0, q[2].Z), patrz), { t = 1, dt = 1 / 60 })
	workspace.CurrentCamera.CFrame = CFrame.lookAt(C * q[1], C * q[2]) -- prawdziwa kamera: inaczej zasłanianie liczy się od punktu zerowego
	Swiat.ustaw(q[2], 1 / 60)
	zrzut({ swiat }, i / 100, CFrame.lookAt(C * q[1], C * q[2]), q[3])
end
''' % (roz[0], roz[1], "false" if wzor == "candy" else "true", modul, "false" if bez else "true", ", ".join(cams)))
p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
open(p, "w", encoding="utf-8", newline="\n").write("\n".join(out))
t0 = time.time()
with open(d, "w", encoding="utf-8") as f:
    r = bieg([LUAU, "--codegen", "-O2", p], stdout=f, stderr=subprocess.PIPE, text=True, encoding="utf-8", timeout=280)
if r.stderr: print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, r.stderr[:2500]))
t1 = time.time()
at = os.path.join(fol, "atlas.png") if fol else ""
if not os.path.exists(at): at = os.path.join(C11, "assets", "processed", "Crycket11", ATLASY.get(wzor, "C11AMix.png"))
Image.open(at).convert("RGB").save(os.path.join(tmp, "atlas.ppm"))
w = bieg(["node", "--max-old-space-size=6000", os.path.join(TU, "maluj_placu.js"), d, tmp, str(roz[0]), str(roz[1]), os.path.join(tmp, "atlas.ppm")], capture_output=True, text=True, encoding="utf-8")
print("\n".join(l for l in w.stdout.splitlines() if not l.startswith("t "))[-3500:], w.stderr[-800:])
im = []
for i, c in enumerate(kam):
    f = os.path.join(tmp, "k%04d.ppm" % (i + 1))
    if os.path.exists(f):
        x = Image.open(f).convert("RGB")
        x.save("%s_%s.jpg" % (os.path.splitext(wy)[0], c if c in KAMERY else "k%d" % (i + 1)), quality=92)
        im.append(x.resize((roz[0] // 2, roz[1] // 2), Image.LANCZOS)); os.remove(f)
if im:
    w, h = im[0].size
    kol = min(kol, len(im))
    A = Image.new("RGB", (w * kol, h * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im): A.paste(x, (i % kol * w, i // kol * h))
    A.save(wy, quality=90)
print("luau %.1f s, rysowanie %.1f s → %s" % (t1 - t0, time.time() - t1, wy))
if not r.stderr: shutil.rmtree(tmp, ignore_errors=True)
