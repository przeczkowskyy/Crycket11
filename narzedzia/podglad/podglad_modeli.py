# -*- coding: utf-8 -*-
"""Podgląd modeli z gry poza Studio: dokładnie te moduły, które budują je u gracza (Zwierzaki, Modele), z obrazkami i wariantami.
python -B narzedzia/podglad/podglad_modeli.py <wynik.jpg> <co> … [--widok 3/4|przod|bok|tyl|gora|gra] [--roz 420x420] [--kol 4] [--t 1] [--bieg 0] [--kot]
  co: zwierzak:<id>[:zwykly|gold|rainbow|diamond|emerald|ruby|cien[:normal|big|huge…]], but:<id>, bramka:<id>, notatnik:<id>, dane:<plik.luau> (format Modele),
      kapsula:<trawa|pustynia|candy|ocean|wulkan|kosmos|lodowiec|miasto|olimp|widmo|smocza|krol>[:uchylenie wieka w radianach, 0–2]
  albo jedno słowo: zwierzaki, buty, bramki, notatniki (wszystkie z katalogu). --widok gra: z kamery gracza, 25 studów; --kot: obok stoi kotek dla skali.
Światło jak w dzień na placu. Pod każdym modelem liczba trójkątów. Potrzebny node i program luau (narzedzia/bin)."""
import os, re, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
WSP = os.path.join(os.path.dirname(P.P), "wspolne")
WSZ = {"zwierzaki": ("zwierzak", ["krolik", "kaczka", "lis", "jelen", "jez", "fenek", "skarabeusz", "sfinks", "mis", "chomik", "owca", "smoczek", "krab", "foka", "osmiornica", "rekin", "wieloryb", "salamandra", "nietoperz", "byk", "feniksik", "cerber", "ufoludek", "robopies", "meduza", "jednorozec", "tygrys", "mors", "sowa", "mamut", "yeti", "narwal", "mysz", "szop", "kameleon", "pantera", "trex", "golab", "baran", "lewek", "hydra", "kirin", "kruk", "pajak", "mumia", "goryl", "manta", "karp", "zuraw", "malpa", "zolw", "ryu", "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune", "aksolotl", "flaming", "kapibara", "leniwiec", "zacmienie", "motyl"]),
       "buty": ("but", ["but%02d" % i for i in range(1, 29)]), "bramki": ("bramka", ["bramka%02d" % i for i in range(1, 26)]), "notatniki": ("notatnik", ["notes%d" % i for i in range(1, 12)])}
WIDOKI = {"3/4": (-32, 18), "przod": (0, 6), "bok": (-90, 8), "tyl": (180, 14), "gora": (-20, 55), "gra": (-20, 24)}
KOD = '''
local Zw, Modele, Postac = require(wezel("RS/Crycket/Zwierzaki")), require(wezel("RS/Crycket/Modele")), require(wezel("RS/Crycket/Postac"))
local RZECZY = { %(rzeczy)s }
local kotek = %(kot)s
for nr, q in RZECZY do
	local dom = nowy("Folder")
	local r, sr, tr = 1, Vector3.new(0, 1, 0), 0
	if q.rodzaj == "zwierzak" then
		local z = Zw.nowy(q.id, if q.wariant == "cien" then "zwykly" else q.wariant, q.rozmiar)
		z:pokaz(true, dom)
		local faza = if %(bieg)s > 0 then %(t)s else nil
		z:ustaw(CFrame.new(), { t = %(t)s, bieg = %(bieg)s, skok = 0, faza = faza })
		z:ustaw(CFrame.new(), { t = %(t)s, bieg = %(bieg)s, skok = 0, faza = faza })
		if q.wariant ~= "zwykly" and q.wariant ~= "cien" then require(wezel("RS/Crycket/Zwierzaki/Siatka")).ozyw(q.wariant, %(t)s) end
		if q.wariant == "cien" then z:sylwetka(true) z:ustaw(CFrame.new(), { t = %(t)s, oko = Vector3.new(0, 3, -20) }) end
		z.dom.Parent = dom
		r, sr = math.max(z.wys * 0.62, z.r * 1.15), Vector3.new(0, z.wys * 0.48, 0)
	elseif q.rodzaj == "kapsula" then -- wielkość jak w scenie (klient/Otwieranie.luau, SRED)
		local d, k, wie = Zw.dane("kapsula_" .. q.id), 2.9, CFrame.identity
		local st = {}
		for _, x in d.kosci do st[x[1]] = Vector3.new(x[3], x[4], x[5]) * k end
		wie = CFrame.new(st.Gora) * CFrame.Angles(q.kat, 0, 0) * CFrame.new(-st.Gora)
		for _, x in require(wezel("RS/Crycket/Zwierzaki/Siatka")).wzor(d, "zwykly") do
			if x.kosc == "Zar" then continue end
			local m = x.m:Clone()
			m.Size, m.Parent = m.Size * k, dom
			m.CFrame = (if x.kosc == "Dol" or x.kosc == "KrawD" then CFrame.identity else wie) * CFrame.new(st[x.kosc])
		end
		r, sr = 2.75, Vector3.new(0, 2.25, 0)
	else
		local d = if q.dane then q.dane() else require(wezel("RS/Crycket/Modele/" .. q.kat .. "/" .. q.id))
		local m = Modele.nowy(d, 1)
		m.dom.Parent = dom
		local a, b = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
		for _, c in m.cz do
			local s = m.st[c.kosc] or Vector3.zero
			c.m.CFrame = CFrame.new(s)
			for _, p in rawget(c.m, "_em").em.w do if math.max(math.abs(p.X), math.abs(p.Y), math.abs(p.Z)) < 1e6 then a, b = a:Min(p + s), b:Max(p + s) end end
		end
		if q.kat == "Buty" then a, b = Vector3.new(-0.7, -0.6, -1.4), Vector3.new(0.7, 0.9, 0.7) end
		sr = (a + b) / 2
		r = (b - a).Magnitude * 0.46
	end
	for _, p in dom:GetDescendants() do
		local e = rawget(p, "_em")
		if e then tr += #e.em.t - 2 end
	end
	local kt = nowy("Folder")
	if kotek then
		local kot = Postac.nowa(require(wezel("RS/DaneKota")), kt, true)
		kot:ustaw(CFrame.new(-r - 2.4, 0, 0), { t = 1, dt = 0.1 })
		r, sr = math.max(r, 3.4) * 1.1, Vector3.new(-(r + 2.4) / 2, 2.4, 0)
	end
	local pod = nowy("Part")
	pod.Size, pod.CFrame, pod.Color, pod.Parent = Vector3.new(400, 0.1, 400), CFrame.new(0, (if q.rodzaj == "zwierzak" then 0 else sr.Y - r) - 0.06, 0), Color3.fromRGB(104, 178, 78), kt
	local a, h = math.rad(%(kat)s), math.rad(%(wys)s)
	local od = %(odl)s or r / math.tan(math.rad(15))
	local oko = sr + Vector3.new(math.sin(a) * math.cos(h), math.sin(h), -math.cos(a) * math.cos(h)) * od
	zrzut({ kt, dom }, nr, CFrame.lookAt(oko, sr), if %(odl)s then 14 else 30)
	print("OPIS|" .. nr .. "|" .. q.id .. (if q.wariant and q.wariant ~= "zwykly" then " " .. q.wariant else "") .. "|" .. tr)
end
'''


def main():
    a = sys.argv[1:]
    op = {"--widok": "3/4", "--roz": "420x420", "--kol": "4", "--t": "1", "--bieg": "0"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    kot = "--kot" in a
    if kot:
        a.remove("--kot")
    if len(a) < 2:
        sys.exit(__doc__)
    wy, co = os.path.abspath(a[0]), []
    for x in a[1:]:
        co += ["%s:%s" % (WSZ[x][0], i) for i in WSZ[x][1]] if x in WSZ else [x]
    rz, podmien = [], {}
    KAT = {"but": "Buty", "bramka": "Bramki", "notatnik": "Notatniki"}
    for d, _, pl in os.walk(os.path.join(WSP, "Modele")):
        for f in pl:
            sc = "RS/Crycket/Modele/" + os.path.relpath(os.path.join(d, f), os.path.join(WSP, "Modele")).replace("\\", "/")[:-5]
            podmien[sc[:-5] if sc.endswith("/init") else sc] = os.path.join(d, f)
    for x in co:
        r, id_ = x.split(":", 1)
        if r == "zwierzak":
            q = (id_.split(":") + ["", ""])[:3]
            rz.append('{ rodzaj = "zwierzak", id = "%s", wariant = "%s", rozmiar = "%s" }' % (q[0], q[1] or "zwykly", q[2] or "normal"))
        elif r == "kapsula":
            q = id_.split(":")
            rz.append('{ rodzaj = "kapsula", id = "%s", kat = %s }' % (q[0], q[1] if len(q) > 1 else "0"))
        elif r == "dane":
            n = "RS/Crycket/Modele/_" + str(len(rz))
            podmien[n] = os.path.abspath(id_)
            rz.append('{ rodzaj = "dane", id = "%s", dane = function() return require(wezel("%s")) end }' % (os.path.basename(id_)[:-5], n))
        else:
            rz.append('{ rodzaj = "%s", id = "%s", kat = "%s" }' % (r, id_, KAT[r]))
    roz = tuple(map(int, op["--roz"].split("x")))
    kat, wys = WIDOKI[op["--widok"]]
    kod = KOD % dict(rzeczy=", ".join(rz), kot="true" if kot else "false", t=op["--t"], bieg=op["--bieg"], kat=kat, wys=wys, odl="25" if op["--widok"] == "gra" else "nil")
    tmp = tempfile.mkdtemp(prefix="c11_modele_")
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, podmien=podmien))
    b = P.luau(p, d)
    if b:
        print("BLAD (numery wierszy dotyczą %s)" % p, b[:2500])
    opis = {}
    for l in open(d, encoding="utf-8"):
        if l.startswith("OPIS|"):
            _, nr, n, tr = l.strip().split("|"); opis[int(nr)] = "%s  %s tr." % (n, tr)
        elif l[:2] not in ("M|", "P|", "B|", "F|", "E|", "I|"):
            print(l.rstrip()[:300])
    r = subprocess.run(["node", os.path.join(TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8")
    print("\n".join(l for l in r.stdout.splitlines() if not l.startswith(("t ", "OPIS")))[:1500], r.stderr[:1500])
    kol = min(int(op["--kol"]), len(rz))
    A = Image.new("RGB", (roz[0] * kol, roz[1] * ((len(rz) + kol - 1) // kol)))
    for i in range(len(rz)):
        f = os.path.join(tmp, "k%04d.ppm" % ((i + 1) * 100))
        if os.path.exists(f):
            x = Image.open(f).convert("RGB")
            ImageDraw.Draw(x).text((8, roz[1] - 18), opis.get(i + 1, ""), fill="white")
            A.paste(x, (i % kol * roz[0], i // kol * roz[1]))
    A.save(wy, quality=92)
    print("→", wy)


if __name__ == "__main__":
    main()
