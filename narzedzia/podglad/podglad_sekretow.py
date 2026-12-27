# -*- coding: utf-8 -*-
"""Film z życia sekretnych zwierzaków w zagrodzie, poza Studio: prawdziwe Zagroda.luau i Sekrety.luau, a dookoła tylko podłoga i płotek (szybko) albo cały plac (--plac 1, wolno).
python -B narzedzia/podglad/podglad_sekretow.py <wynik.mp4> <id>[,<id>…] [--sek 6.6] [--fps 15] [--roz 667x375] [--kam x,y,z:x,y,z[:fov]] [--stale 1] [--idz 8,-16] [--obok krolik:normal,lis:big] [--miejsce 0,-14[;-9,2;…]] [--kot -28.5,65] [--klatki 12] [--kol 4] [--plac 1] [--od 0]
  pierwszy z podanych zaczyna popis zaraz po starcie filmu; --stale 1: bez popisu, zwykłe życie; --idz: pierwszy idzie w to miejsce; --kam: układ lobby, bez tego wysokość i odległość kamery gracza, który wszedł do zagrody; --miejsce: gdzie stoją sekretne, po kolei (układ zagrody, w cudzysłowie); --kot: gdzie stoi kotek gracza (układ lobby);
  --od: ile sekund popisu przeskoczyć. Obok filmu powstaje <wynik>.jpg: --klatki kadrów z podpisaną sekundą popisu. Zielona kreska to miejsce napisu z zarobkiem.
python -B narzedzia/podglad/podglad_sekretow.py --test <folder poza repo> [1|2|3]     → próby z test_sekretow.luau (całość albo jedna część)
Potrzebny node, ffmpeg i program luau (narzedzia/bin)."""
import os, re, shutil, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
KOD = '''
local RSW = function(n) return require(wezel("RS/Crycket/" .. n)) end
local Swiat, LD, Postac, Zag = RSW("Swiat"), RSW("LobbyDane"), RSW("Postac"), RSW("Zwierzaki/Zagroda")
local Sek = RSW("Zwierzaki/Sekrety")
local cam = workspace.CurrentCamera
cam.ViewportSize = { X = %(w)d, Y = %(h)d }
local swiat, znaki = nowy("Folder"), nowy("Folder")
swiat.Parent = workspace
Swiat.kotwicz(1)
local C, Z3 = Swiat.lobby(), LD.ZAGRODY[3]
local od, do_, fov = %(kam)s
cam.CFrame, cam.FieldOfView = CFrame.lookAt(C * od, C * do_), fov
local KOT = Vector3.new(%(kot)s)
Swiat.p = KOT
local function deska(x, y, z, sx, sy, sz, r, g, b)
	local d = nowy("Part")
	d.Size, d.Color, d.Material = Vector3.new(sx, sy, sz), Color3.fromRGB(r, g, b), "Material.SmoothPlastic"
	d.CFrame = C * Z3.cf * CFrame.new(x, y, z)
	d.Parent = swiat
end
if %(plac)d > 0 then
	local lobby = RSW("Lobby").nowe(swiat)
	lobby:mojaZagroda(3)
	lobby:ustaw(1, 1 / 60, { gracz = LD.START })
else -- sama zagroda: niebo, trawa, podłoga w kafle, płotek, dróżka
	deska(0, 40, 105, 420, 160, 1, 255, 255, 255)
	local niebo = swiat:GetChildren()[#swiat:GetChildren()]
	niebo.Material, niebo.Color = "Material.Neon", Color3.fromRGB(96, 158, 214)
	deska(0, -0.6, 10, 420, 1, 190, 96, 176, 72)
	for i = 0, 3 do for j = 0, 7 do
		local q = (i + j) %% 2 * 8
		deska(-12.75 + 8.5 * i, -0.45, -29.75 + 8.5 * j, 8.5, 1, 8.5, 150 + q, 206 + q, 148 + q)
	end end
	deska(0, -0.48, -46, 11, 1, 24, 214, 178, 126)
	for _, s in { -1, 1 } do
		deska(17 * s, 1.6, 0, 0.7, 0.7, 68, 70, 168, 96)
		deska(11 * s, 1.6, -34, 12, 0.7, 0.7, 70, 168, 96)
		for j = -4, 4 do deska(17 * s, 0.8, 8.2 * j, 1, 2, 1, 196, 200, 204) end
	end
	deska(0, 1.6, 34, 34, 0.7, 0.7, 70, 168, 96)
end
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, swiat, false)
kot:ustaw(C * CFrame.lookAt(KOT, Vector3.new(do_.X, 0, do_.Z)), { t = 1, dt = 1 / 60 })
math.randomseed(5)
local w = {}
for i, id in { %(ids)s } do w[#w + 1] = { uid = "s" .. i, id = id, wariant = "zwykly", rozmiar = (RSW("Katalog").wg.PETY[id] or {}).rozmiar or "huge", dochod = 1.2e6 } end -- bohater ma jedną wielkość, wpisaną w Katalogu
local ILU = #w
for i, q in { %(obok)s } do w[#w + 1] = { uid = "o" .. i, id = q[1], wariant = "zwykly", rozmiar = q[2], dochod = 350 } end
local g = Zag.nowa(swiat, Z3)
g:pety(w)
local STOJA = { %(miejsce)s }
local MIEJSCA = { { -9.5, 3 }, { 9.5, 4 }, { -11.5, -11 }, { 11.8, -10 }, { 0, 9 }, { -6, 16 }, { 7, 17 }, { 0, 22 } }
for i, p in g.p do
	p.stan, p.czas, p.kat, p.wejscie = "stoi", 99, math.random() * 6, 1
	if p.sek then p.sek.czeka = 1e6 end
	local s, nr = string.sub(p.uid, 1, 1) == "s", tonumber(string.sub(p.uid, 2))
	local q = if s and STOJA[nr] then STOJA[nr] else MIEJSCA[nr + (if s then 4 else 0)] or { 0, 12 }
	p.x, p.y = q[1], q[2]
end
local t, dt = 100, 1 / 30
local function krok(d)
	t += d
	g:ustaw(t, d)
end
local pierwszy
for _, p in g.p do if p.uid == "s1" then pierwszy = p end end
if %(stale)d > 0 then
	for _, p in g.p do p.czas = 0.2 + math.random() end
	local cel = { %(idz)s }
	if cel[1] then for _ = 1, 45 do krok(dt) end pierwszy.stan, pierwszy.cx, pierwszy.cy, pierwszy.czas = "idzie", cel[1], cel[2], 9 else pierwszy.czas = 0.05 for _ = 1, 45 do krok(dt) end end
else
	for _ = 1, 30 do krok(dt) end
	Sek.popis(pierwszy)
	for _, p in g.p do if p ~= pierwszy then p.czas = 0.3 + 3 * math.random() end end
	for _ = 1, 1 + math.round(%(od)s / dt) do krok(dt) end
end
local FPS, KL = %(fps)d, math.round(%(sek)s * %(fps)d)
local najw = 0
for nr = 1, KL do
	for _, d in znaki:GetChildren() do d.Parent = nil end
	local stud = cam.ViewportSize.Y / 2 / math.tan(math.rad(cam.FieldOfView / 2))
	for _, p in g.p do -- miejsce napisu
		local n = p.napis
		if not (n and n.jest) then continue end
		local pr = RSW("Zwierzaki/Zarobki").przed(p)
		local sr = C * g.miejsce * n.at._p.CFrame.Position
		local m = n.px * (-cam.CFrame:PointToObjectSpace(sr).Z - pr) / stud
		local b = nowy("Part")
		b.Material, b.Color, b.Size = "Material.Neon", Color3.fromRGB(120, 220, 90), Vector3.new(p.szer * m, 5 * m, 0.02)
		b.CFrame = (cam.CFrame.Rotation + sr + cam.CFrame.LookVector * -pr) * CFrame.new(0, 3.2 * m, 0)
		b.Parent = znaki
	end
	print(("SEK %%d %%.3f %%s"):format(nr, pierwszy.sek.x or -1, pierwszy.stan))
	zrzut({ swiat, znaki }, nr / 100, cam.CFrame, fov)
	for _ = 1, 2 do krok(1 / FPS / 2) end
	local ile = 0
	for _, d in g.dom:GetDescendants() do if d.Name == "Sekret" and d.Position.Y > -30 then ile += 1 end end
	najw = math.max(najw, ile)
end
print("KOSTKI najwięcej naraz " .. najw)
'''


def film(a):
    op = {"--sek": "6.6", "--fps": "15", "--roz": "667x375", "--kam": "-18,13,42:-19,5.5,74", "--stale": "0", "--idz": "", "--obok": "krolik:normal,lis:big,kaczka:normal,chomik:big,owca:normal", "--miejsce": "0,-14", "--kot": "-28.5,65", "--klatki": "12", "--kol": "4", "--plac": "0", "--od": "0"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    if len(a) < 2:
        sys.exit(__doc__)
    wy, ids = os.path.abspath(a[0]), a[1].split(",")
    roz = tuple(map(int, op["--roz"].split("x")))
    q = op["--kam"].split(":")
    kod = KOD % dict(w=roz[0], h=roz[1], kam="Vector3.new(%s), Vector3.new(%s), %s" % (q[0], q[1], q[2] if len(q) > 2 else "50"), plac=int(op["--plac"]), ids=", ".join('"%s"' % i for i in ids),
                     obok=", ".join('{ "%s", "%s" }' % tuple(x.split(":")) for x in op["--obok"].split(",") if x), miejsce=", ".join("{ %s }" % x for x in op["--miejsce"].split(";")), kot="%s, 0, %s" % tuple(op["--kot"].split(",")), stale=int(op["--stale"]), idz=op["--idz"], od=op["--od"], fps=int(op["--fps"]), sek=op["--sek"])
    tmp = tempfile.mkdtemp(prefix="c11_sekrety_")
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, podmien={"RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"]}))
    t0 = time.time()
    b = P.luau(p, d, 280)
    if b:
        print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
    sek = []
    for l in open(d, encoding="utf-8"):
        if l.startswith("SEK "):
            sek.append(l.split()[2:])
        elif l.startswith("KOSTKI"):
            print(l.strip())
    t1 = time.time()
    r = subprocess.run(["node", "--max-old-space-size=4000", os.path.join(TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8")
    if r.stderr:
        print(r.stderr[:800])
    kl = [os.path.join(tmp, "k%04d.ppm" % (i + 1)) for i in range(len(sek))]
    kl = [k for k in kl if os.path.exists(k)]
    if kl:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", op["--fps"], "-i", os.path.join(tmp, "k%04d.ppm"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", wy], stdin=subprocess.DEVNULL)
        n, kol = min(int(op["--klatki"]), len(kl)), int(op["--kol"])
        A = Image.new("RGB", (roz[0] * kol, roz[1] * ((n + kol - 1) // kol)))
        dr, f = ImageDraw.Draw(A), ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Regular.ttf"), 24)
        for i in range(n):
            j = round(i * (len(kl) - 1) / max(1, n - 1))
            x, y = i % kol * roz[0], i // kol * roz[1]
            A.paste(Image.open(kl[j]).convert("RGB"), (x, y))
            dr.text((x + 8, y + 4), ("%.2f s" % float(sek[j][0])) if float(sek[j][0]) >= 0 else "%.2f s %s" % (j / int(op["--fps"]), sek[j][1]), font=f, fill="white", stroke_width=3, stroke_fill="black")
        A.save(os.path.splitext(wy)[0] + ".jpg", quality=90)
    print("%d klatek, luau %.1f s, malowanie %.1f s → %s" % (len(kl), t1 - t0, time.time() - t1, wy))
    if not b:
        shutil.rmtree(tmp, ignore_errors=True)
    return 1 if b or not kl else 0


def test(a):
    os.makedirs(a[0], exist_ok=True)
    czas = open(os.path.join(TU, "test_kapsuly.luau"), encoding="utf-8").read().split("--#MODULY#--")[0]  # ten sam zegar, wątki i liczenie instancji
    kod = open(os.path.join(TU, "test_sekretow.luau"), encoding="utf-8").read()
    p, d = os.path.join(a[0], "_sekrety.luau"), os.path.join(a[0], "_sekrety.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej('local CZESC = "%s"\n' % (a[1] if len(a) > 1 else "") + kod, czas))
    b = P.luau(p, d)
    o = open(d, encoding="utf-8").read()
    print(o[-5000:])
    if b:
        print("BLAD", b[:2500])
    return 0 if not b and "WSZYSTKO DOBRZE" in o else 1


if __name__ == "__main__":
    a = sys.argv[1:]
    sys.exit(test(a[1:]) if len(a) > 1 and a[0] == "--test" else film(a))
