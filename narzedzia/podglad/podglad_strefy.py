# -*- coding: utf-8 -*-
"""Podgląd pasa z boiskiem poza Studio: te same moduły co w grze, ze wszystkimi obrazkami, z tych samych kamer dla każdej strefy.
python -B narzedzia/podglad/podglad_strefy.py <wynik.jpg> <trawa|pustynia|candy|ocean|wulkan|kosmos|lodowiec|miasto|olimp|widmo|smocza> <kamera> … [--obok trawa,candy] [--plac] [--okno] [--obroncy] [--nastroj noc|papier] [--t 1] [--radosc 0] [--roz 1600x740] [--kol 2]
  kamera: nazwa z listy KAMERY albo x,y,z:x,y,z[:fov] w układzie boiska (bramka z = −33, piłka z = 62, wejście na pas z = 88, x od −73 do 73)
  --obok: zbuduj też sąsiednie pasy (widać je z daleka), --plac: także plac startowy. --okno: w świecie stoi tylko to, co w grze stoi przy kotku (Swiat.blok); pas,
  którego nie ma w --obok, jest wtedy jak jeszcze niezbudowany. Kotek stoi w punkcie, na który patrzy kamera (bez niego: --bezkota).
  --obroncy: przed kotkiem stoi trójka obrońców w barwach tej krainy (dwóch przodem, jeden bokiem), żeby sprawdzić, czy nie giną na murawie.
Wynik: arkusz, a obok osobne pliki <wynik>_<kamera>.jpg w pełnym rozmiarze. Na końcu liczby: części, trójkąty na mapie i najcięższe wzory.
Potrzebny node i program luau (narzedzia/bin)."""
import os, shutil, subprocess, sys, tempfile, time
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
KAMERY = {
    "wejscie": "0,12,120:0,4.2,95:50",       # gracz wchodzi na pas: z placu albo z poprzedniego boiska
    "strzal": "0,12,88:0,4.2,63:50",         # gracz przy piłce, przed nim bramka
    "srodek": "0,12,44:0,4.2,19:50",          # w połowie boiska
    "bok": "-18,9,22:14,3,-6:50",            # ukosem na trybunę i narożnik
    "bramka": "10,8,-14:-2,3.4,-33:50",      # bramka z bliska
    "przejscie": "21,12,-12:21,4.2,-37:50",  # przejście obok bramki na następny pas (na olimpie: koniec świata)
    "luk": "6,6,108:22,7,88:50",              # łuk wejściowy z bliska (każdy pas oprócz łąki)
    "powrot": "0,12,-8:0,4.2,17:50",         # z powrotem w stronę placu
    "trybuna": "6,5,14:30,3,8:50",           # publiczność z bliska
    "gora": "0,108,102:0,0,14:55",              # całość z góry
}
KOD = '''
local RSW = function(n) return require(wezel("RS/Crycket/" .. n)) end
local Swiat, LD, Boisko, Postac = RSW("Swiat"), RSW("LobbyDane"), RSW("Boisko"), RSW("Postac")
workspace.CurrentCamera.ViewportSize = { X = %(w)d, Y = %(h)d }
local NRY = { trawa = 1, pustynia = 2, candy = 3, ocean = 4, wulkan = 5, kosmos = 6, lodowiec = 7, miasto = 8, olimp = 9, widmo = 10, smocza = 11 }
local swiat = nowy("Folder")
local t0 = os.clock()
local pola = {}
for _, id in { %(strefy)s } do
	pola[id] = Boisko.nowe(swiat, id, if %(okno)s then {} else nil)
	print(("CZAS %%s %%.1f s"):format(id, os.clock() - t0))
end
local s, nr = pola["%(strefa)s"], NRY["%(strefa)s"]
do
	local czesci, naMapie, t = 0, 0, {}
	for _, p in s.kl.cz do
		czesci += 1
		local e = rawget(p, "_em")
		local ile = if e then #e.em.t else 12
		naMapie += ile
		local n = p.Name .. (if p.TextureID and p.TextureID ~= "" then "" else " (bez obrazka)")
		t[n] = t[n] or { 0, 0 }
		t[n][1] += 1
		t[n][2] += ile
	end
	local l = {}
	for n, q in t do table.insert(l, { n, q[1], q[2] }) end
	table.sort(l, function(a, b) return a[3] > b[3] end)
	local o = {}
	for i = 1, math.min(#l, 34) do o[i] = l[i][1] .. " " .. l[i][2] .. "x = " .. l[i][3] end
	print(("PAS %(strefa)s: części %%d, trójkąty na mapie %%d (cel: do 110 tys.), siatek %%d"):format(czesci, naMapie, LICZ.siatki))
	print("najcięższe: " .. table.concat(o, "; "))
end
if %(plac)s then
	local pl = RSW("Lobby").nowe(swiat, %(okno)s)
	pl:ustaw(1, 1 / 60, { gracz = LD.START })
end
s:czynne(true)
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, swiat, false)
local M = Vector3.new(0, 0, LD.Z[nr])
local obr = {}
if %(obroncy)s then
	local Obr = require(wezel("RS/Obroncy"))
	for i = 1, 3 do obr[i] = Postac.nowa(Obr.dane(require(wezel("RS/KotObroncy")), "%(strefa)s"), swiat, nil) end
end
for i, q in { %(kam)s } do
	local C = Swiat.lobby()
	local oko, cel = q[1] + M, q[2] + M
	if %(kot)s then
		kot:ustaw(C * CFrame.lookAlong(Vector3.new(cel.X, 0, cel.Z), (cel - oko) * Vector3.new(1, 0, 1)), { t = 1, dt = 1 / 60 })
	else
		kot:ustaw(CFrame.new(0, -500, 0), { t = 1, dt = 1 / 60 })
	end
	for j, o in obr do
		local przod = ((cel - oko) * Vector3.new(1, 0, 1)).Unit
		local bok = Vector3.new(-przod.Z, 0, przod.X)
		o:ustaw(C * CFrame.lookAlong(cel * Vector3.new(1, 0, 1) + przod * (7 + 5 * (j %% 2)) + bok * (7 * (j - 2) + 2), if j == 3 then bok else -przod), { t = j, dt = 1 / 60, bieg = if j == 3 then 1 else 0, faza = 1 })
	end
	workspace.CurrentCamera.CFrame = CFrame.lookAt(C * oko, C * cel)
	Swiat.dokoncz(cel)
	for _ = 1, 30 do Swiat.ustaw(cel, 1 / 30) end
	for _, q in pola do q:ustaw(%(t)s, %(radosc)s) end -- dopiero teraz: daleki od kotka pas się nie rusza
	local nas = "%(nastroj)s"
	if nas ~= "" then
		s:nastroj(nas, C * cel, C * cel)
		s:fala(300, 0)
	end
	zrzut({ swiat }, i / 100, CFrame.lookAt(C * oko, C * cel), q[3])
end
'''


def main():
    a = sys.argv[1:]
    op = {"--obok": "", "--nastroj": "", "--t": "1", "--radosc": "0", "--roz": "1600x740", "--kol": "2"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    fl = {}
    for f in ("--plac", "--bezkota", "--okno", "--obroncy"):
        fl[f] = f in a
        if f in a:
            a.remove(f)
    if len(a) < 3:
        sys.exit(__doc__)
    wy, strefa, kam = os.path.abspath(a[0]), a[1], a[2:]
    roz, kol = tuple(map(int, op["--roz"].split("x"))), int(op["--kol"])
    strefy = [strefa] + [x for x in op["--obok"].split(",") if x]
    cams = []
    for c in kam:
        q = KAMERY.get(c, c).split(":")
        cams.append("{ Vector3.new(%s), Vector3.new(%s), %s }" % (q[0], q[1], q[2] if len(q) > 2 else "50"))
    kod = KOD % dict(w=roz[0], h=roz[1], strefy=", ".join('"%s"' % x for x in strefy), strefa=strefa, plac="true" if fl["--plac"] else "false", okno="true" if fl["--okno"] else "false", obroncy="true" if fl["--obroncy"] else "false", t=op["--t"], radosc=op["--radosc"],
                     kam=", ".join(cams), kot="false" if fl["--bezkota"] else "true", nastroj=op["--nastroj"])
    tmp = tempfile.mkdtemp(prefix="c11_strefa_")
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, podmien={"RS/Obroncy": os.path.join(K.ZR, "klient", "Obroncy.luau"), "RS/KotObroncy": os.path.join(K.ZR, "pojedynek", "Ataki", "zwykly", "DaneKota.luau"), "RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"]}))
    t0 = time.time()
    b = P.luau(p, d, 280)
    if b:
        print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
    t1 = time.time()
    r = subprocess.run(["node", "--max-old-space-size=6000", os.path.join(TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8")
    print("\n".join(l for l in r.stdout.splitlines() if not l.startswith("t "))[:3500], r.stderr[:800])
    im = []
    for i, c in enumerate(kam):
        f = os.path.join(tmp, "k%04d.ppm" % (i + 1))
        if os.path.exists(f):
            x = Image.open(f).convert("RGB")
            x.save("%s_%s.jpg" % (os.path.splitext(wy)[0], c if c in KAMERY else "k%d" % (i + 1)), quality=92)
            im.append(x.resize((roz[0] // 2, roz[1] // 2), Image.LANCZOS))
    if im:
        w, h = im[0].size
        kol = min(kol, len(im))
        A = Image.new("RGB", (w * kol, h * ((len(im) + kol - 1) // kol)))
        for i, x in enumerate(im):
            A.paste(x, (i % kol * w, i // kol * h))
        A.save(wy, quality=90)
    print("luau %.1f s, rysowanie %.1f s → %s" % (t1 - t0, time.time() - t1, wy))
    if not b:
        shutil.rmtree(tmp, ignore_errors=True)
    return 1 if b or not im else 0


if __name__ == "__main__":
    sys.exit(main())
