# -*- coding: utf-8 -*-
"""Podgląd zagród ze zwierzakami, ich nazwami i napisami „(moneta) +1.2K/s” poza Studio: prawdziwy plac, prawdziwe Zagroda.luau i Zarobki.luau. Litery i monety są z małych klocków w tych miejscach i wielkościach,
w których rysuje je gra, więc widać też, co je zasłania.
python -B narzedzia/podglad/podglad_zagrod.py <wynik.jpg> <kamera> … [--ile 20,5,20,12,20,20] [--roz 667x375] [--kol 2] [--sek 8] [--kolosy 1] [--zestaw infinite:1,galactic:2,normal:14] [--miejsca 20] [--hop 0.1] [--gatunki krolik,trex] [--sama 1]
  kamera: nazwa z listy KAMERY albo x,y,z:x,y,z[:fov] (układ lobby); --ile: zwierzaki w zagrodach 1–6; --kolosy: ile pierwszych jest colossal; --sek: ile sekund chodzą przed zdjęciem;
  --zestaw: wielkości w każdej zagrodzie zamiast --ile i --kolosy; --miejsca: ile miejsc ma nasza zagroda (nr 3); --hop: tyle sekund po zakupie miejsca; --gatunki: te po kolei zamiast wszystkich; --sama: zwierzaki tylko w naszej zagrodzie (nr 3), bez wariantów
Wynik: arkusz, a obok osobne pliki <wynik>_<kamera>.jpg w pełnym rozmiarze. Potrzebny node i program luau (narzedzia/bin)."""
import os, re, shutil, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
KAMERY = {  # kamera gracza: 24 studa za kotkiem i 12 nad ziemią
    "przed": "-19,12,28:-19,4.2,52",       # przed zagrodą nr 3
    "wejscie": "-19,12,38:-19,4.2,62",     # w bramie zagrody nr 3
    "srodek": "-19,12,58:-19,4.2,82",      # w środku zagrody nr 3
    "skrajna": "95,12,28:95,4.2,52",       # przed ostatnią zagrodą
    "krag": "-26.6,12,26.5:-26.6,4.2,50.5",      # w kręgu E przed tabliczką zagrody nr 3
    "plac": "-6,12,0:-6,4.2,24",            # z placu na zagrody
    "daleko": "0,12,-18:0,4.2,6",          # ze środka placu
    "bok": "30,12,40:8,4.2,54",            # ukosem wzdłuż bram
}
KOD = '''
local RSW = function(n) return require(wezel("RS/Crycket/" .. n)) end
local Swiat, LD, Postac, Katalog, Zag = RSW("Swiat"), RSW("LobbyDane"), RSW("Postac"), RSW("Katalog"), RSW("Zwierzaki/Zagroda")
local Zar = RSW("Zwierzaki/Zarobki")
local cam = workspace.CurrentCamera
cam.ViewportSize, cam.FieldOfView, cam.CFrame = { X = %(w)d, Y = %(h)d }, 50, Swiat.lobby() * CFrame.new(0, 12, 20)
local swiat, litery = nowy("Folder"), nowy("Folder")
swiat.Parent = workspace
local lobby = RSW("Lobby").nowe(swiat)
lobby:mojaZagroda(3)
lobby:ustaw(1, 1 / 60, { gracz = LD.START })
math.randomseed(5)
local ZEST = { %(zestaw)s }
local GAT = { %(gatunki)s }
local ROZ = { "normal", "small", "normal", "big", "normal", "normal", "huge", "normal", "small", "big" }
local zag = {}
for nr, ile in { %(ile)s } do
	local w = {}
	if %(sama)d > 0 and nr ~= 3 then continue end
	if #ZEST > 0 then ile = #ZEST end
	for i = 1, ile do w[i] = { uid = nr .. "_" .. i, id = GAT[(i + nr) %% math.max(1, #GAT) + 1] or Katalog.PETY[(i * 5 + nr) %% #Katalog.PETY + 1].id, wariant = if %(sama)d > 0 then "zwykly" else Katalog.WARIANTY[(i // 2 + nr) %% #Katalog.WARIANTY + 1].id, rozmiar = if #ZEST > 0 then ZEST[i] elseif i <= %(kolosy)d then "colossal" else ROZ[(i + nr) %% 10 + 1] } end
	zag[nr] = Zag.nowa(swiat, LD.ZAGRODY[nr])
	zag[nr]:pety(w)
	lobby:tabliczka(nr, "PLAYER " .. nr)
	local m = math.max(ile, %(miejsca)d)
	local function moja(x) return { ile = ile, miejsca = x, cena = require(wezel("RS/Crycket/Wzory")).cenaMiejsca(x), stac = true, klawisz = "E", moja = true } end
	lobby:licznik(nr, if nr == 3 then moja(m) else { ile = ile })
	if nr == 3 and %(hop)s > 0 then
		lobby:licznik(nr, moja(m + 1))
		for _ = 1, math.round(%(hop)s * 60) do lobby:ustaw(1, 1 / 60, { gracz = LD.START }) end
	end
end
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, swiat, false)
local ZN = { %(znaki)s } -- [znak] = { szerokość, { rząd, od, do }, … }
local GR = { %(grube)s } -- to samo z obrysem
local MON = { %(moneta)s } -- { rząd od środka, od, do, barwa }: piksele monety, każdy ma pół piksela litery
local t = 0
for i, q in { %(kam)s } do
	local C = Swiat.lobby()
	cam.CFrame, cam.FieldOfView = CFrame.lookAt(C * q[1], C * q[2]), q[3]
	kot:ustaw(C * CFrame.lookAlong(Vector3.new(q[2].X, 0, q[2].Z), (q[2] - q[1]) * Vector3.new(1, 0, 1)), { t = 1, dt = 1 / 60 })
	Swiat.p = q[2] -- olbrzym przed kotkiem robi się przezroczysty
	for _ = 1, %(sek)d * 30 do
		t += 1 / 30
		for _, z in zag do z:ustaw(t, 1 / 30) end
	end
	for _ = 1, 30 do Swiat.ustaw(q[2], 1 / 30) end
	for _, d in litery:GetChildren() do d.Parent = nil end
	local stud, ile, naj, nazw = cam.ViewportSize.Y / 2 / math.tan(math.rad(cam.FieldOfView / 2)), 0, {}, 0
	for nr, g in zag do
		for _, p in g.p do
			local n = p.napis
			if not (n and n.jest) then continue end
			ile += 1
			naj[n.px] = (naj[n.px] or 0) + 1
			local sr = C * g.miejsce * n.at._p.CFrame.Position
			local gl = -cam.CFrame:PointToObjectSpace(sr).Z - Zar.przed(p)
			local m = n.px * gl / stud -- piksel litery w studach
			local dol = cam.CFrame.Rotation + sr + cam.CFrame.LookVector * -Zar.przed(p)
			local function rysuj(zb, barwa, przod, x, tekst, m, gora)
				for j = 1, #tekst do
					local zn = string.upper(string.sub(tekst, j, j))
					local d = zb[zn]
					for e = 2, #d do
						local b = nowy("Part")
						b.Material, b.Color = "Material.Neon", if barwa and gora == 0 and string.find("KMBTQA", zn, 1, true) then Color3.fromRGB(255, 222, 96) else barwa or Color3.fromRGB(36, 26, 78)
						b.Size = Vector3.new((d[e][3] - d[e][2]) * m, m, 0.01)
						b.CFrame = dol * CFrame.new((x + (d[e][2] + d[e][3]) / 2) * m, gora + (5.2 - d[e][1]) * m, przod)
						b.Parent = litery
					end
					x += d[1]
				end
			end
			local mo = Zar.MONETA -- bok monety w pikselach litery
			local od = mo + Zar.ODSTEP - p.szer / 2
			rysuj(GR, nil, 0, od, p.zarobek, m, 0)
			rysuj(ZN, Color3.fromRGB(150, 240, 110), 0.03, od, p.zarobek, m, 0)
			if n.nazwa then
				nazw += 1
				rysuj(GR, nil, 0, -p.szerN / 2, p.nazwa, n.pn * gl / stud, Zar.NAD * m)
				rysuj(ZN, p.barwaN, 0.03, -p.szerN / 2, p.nazwa, n.pn * gl / stud, Zar.NAD * m)
			end
			local mx, my = (mo - p.szer) / 2, 3.2
			for _, e in MON do
				local b = nowy("Part")
				b.Material, b.Color, b.Size = "Material.Neon", e[4], Vector3.new((e[3] - e[2]) * mo / 17 * m, mo / 17 * m, 0.01)
				b.CFrame = dol * CFrame.new((mx + (e[2] + e[3]) / 2 * mo / 17) * m, (my - e[1] * mo / 17) * m, 0.06)
				b.Parent = litery
			end
		end
	end
	local T = RSW("Lobby").TABLICA
	for nr, l in lobby.liczniki do -- litery na tabliczkach z liczbą zwierzaków
		if not l.uklad or not l.d or l.gui.Enabled == false then continue end
		local baza = l.wsz[#l.wsz].CFrame * CFrame.new(0, 0, -0.07)
		local function klocek(x0, x1, y0, y1, warstwa, barwa) -- w punktach płótna
			local b = nowy("Part")
			b.Material, b.Color, b.Size = "Material.Neon", barwa, Vector3.new((x1 - x0) * T.x, (y1 - y0) * T.y, 0.01)
			b.CFrame = baza * CFrame.new((T.w - x0 - x1) / 2 * T.x, (T.h - y0 - y1) / 2 * T.y, -0.02 * warstwa)
			b.Parent = litery
		end
		for w, q in l.uklad do
			if q.t then
				local sz = 0
				for j = 1, #q.t do sz += ZN[string.upper(string.sub(q.t, j, j))][1] end
				local x = q.x - sz * q.px / 2
				for j = 1, #q.t do
					local d = ZN[string.upper(string.sub(q.t, j, j))]
					for e = 2, #d do klocek(x + d[e][2] * q.px, x + d[e][3] * q.px, q.y + (d[e][1] - 3.5) * q.px, q.y + (d[e][1] - 2.5) * q.px, w, q.k) end
					x += d[1] * q.px
				end
			elseif q.moneta then
				for _, e in MON do klocek(q.x + e[2] * q.w / 17, q.x + e[3] * q.w / 17, q.y + (e[1] - 0.5) * q.h / 17, q.y + (e[1] + 0.5) * q.h / 17, w, e[4]) end
			else
				klocek(q.x - q.w / 2, q.x + q.w / 2, q.y - q.h / 2, q.y + q.h / 2, w, q.k)
			end
		end
	end
	local o = {}
	for px, c in naj do table.insert(o, c .. " × " .. px) end
	print(("KADR %%d: napisów %%d, z nazwą %%d (ile × piksel litery): %%s"):format(i, ile, nazw, table.concat(o, ", ")))
	zrzut({ swiat, litery }, i / 100, cam.CFrame, q[3])
end
'''


def znaki():
    f = ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Regular.ttf"), 8)
    zw, gr = [], []
    for z in "0123456789.+/' ABCDEFGHIJKLMNOPQRSTUVWXYZ":
        w = round(f.getlength(z))
        im = Image.new("1", (w + 2, 14), 0)
        d = ImageDraw.Draw(im)
        d.fontmode = "1"
        d.text((1, 1), z, font=f, fill=1)
        pk = {(x - 1, y) for y in range(14) for x in range(w + 2) if im.getpixel((x, y))}
        dol = 8  # rząd tuż pod wielkimi literami
        for lista, zb in ((zw, pk), (gr, {(x + a, y + b) for x, y in pk for a in (-1, 0, 1) for b in (-1, 0, 1)})):
            od = []
            for y in sorted({q[1] for q in zb}):
                xs = sorted(q[0] for q in zb if q[1] == y)
                a = b = xs[0]
                for x in xs[1:] + [999]:
                    if x != b + 1:
                        od.append("{ %d, %d, %d }" % (y - dol + 5, a, b + 1))
                        a = x
                    b = x
            lista.append('["%s"] = { %d, %s }' % (z, w, ", ".join(od)))
    return ", ".join(zw), ", ".join(gr)


def moneta():  # piksele monety z atlasu ekranu, wiersz po wierszu
    a = re.search(r'moneta_m = \{ "(\w+)", (\d+), (\d+), (\d+), (\d+)', open(os.path.join(os.path.dirname(K.ZR), "zrodla", "wspolne", "Atlas.luau"), encoding="utf-8").read())
    x, y, w, h = map(int, a.groups()[1:])
    im = Image.open(os.path.join(os.path.dirname(K.ZR), "assets", "processed", "Crycket11", "C11%s.png" % a[1])).convert("RGBA").crop((x, y, x + w, y + h)).resize((17, 17), Image.NEAREST)
    od = []
    for j in range(17):
        i = 0
        while i < 17:
            c, e = im.getpixel((i, j)), i + 1
            while e < 17 and im.getpixel((e, j)) == c:
                e += 1
            if c[3] > 128:
                od.append("{ %d, %.1f, %.1f, Color3.fromRGB(%d, %d, %d) }" % (j - 8, i - 8.5, e - 8.5, *c[:3]))
            i = e
    return ", ".join(od)


def main():
    a = sys.argv[1:]
    op = {"--ile": "20,5,20,12,20,20", "--roz": "667x375", "--kol": "2", "--sek": "8", "--kolosy": "1", "--zestaw": "", "--miejsca": "12", "--hop": "0", "--gatunki": "", "--sama": "0"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    if len(a) < 2:
        sys.exit(__doc__)
    wy, kam, kol = os.path.abspath(a[0]), a[1:], int(op["--kol"])
    roz = tuple(map(int, op["--roz"].split("x")))
    cams = []
    for c in kam:
        q = KAMERY.get(c, c).split(":")
        cams.append("{ Vector3.new(%s), Vector3.new(%s), %s }" % (q[0], q[1], q[2] if len(q) > 2 else "50"))
    zw, gr = znaki()
    zest = [r for q in op["--zestaw"].split(",") if q for r in [q.split(":")[0]] * int(q.split(":")[1])]
    kod = KOD % dict(sama=int(op["--sama"]), gatunki=", ".join('"%s"' % g for g in op["--gatunki"].split(",") if g), zestaw=", ".join('"%s"' % r for r in zest), miejsca=int(op["--miejsca"]), hop=op["--hop"], w=roz[0], h=roz[1], ile=op["--ile"], kolosy=int(op["--kolosy"]), sek=int(op["--sek"]), kam=", ".join(cams), znaki=zw, grube=gr, moneta=moneta())
    tmp = tempfile.mkdtemp(prefix="c11_zagrody_")
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, podmien={"RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"]}))
    t0 = time.time()
    b = P.luau(p, d, 280)
    if b:
        print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
    for l in open(d, encoding="utf-8"):
        if l.startswith("KADR"):
            print(l.rstrip())
    r = subprocess.run(["node", "--max-old-space-size=6000", os.path.join(TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8")
    if r.stderr:
        print(r.stderr[:800])
    im = []
    for i, c in enumerate(kam):
        f = os.path.join(tmp, "k%04d.ppm" % (i + 1))
        if os.path.exists(f):
            x = Image.open(f).convert("RGB")
            x.save("%s_%s.jpg" % (os.path.splitext(wy)[0], c if c in KAMERY else "k%d" % (i + 1)), quality=94)
            im.append(x)
    if im:
        A = Image.new("RGB", (roz[0] * min(kol, len(im)), roz[1] * ((len(im) + kol - 1) // kol)))
        for i, x in enumerate(im):
            A.paste(x, (i % kol * roz[0], i // kol * roz[1]))
        A.save(wy, quality=92)
    print("%.1f s → %s" % (time.time() - t0, wy))
    if not b:
        shutil.rmtree(tmp, ignore_errors=True)
    return 1 if b or not im else 0


if __name__ == "__main__":
    sys.exit(main())
