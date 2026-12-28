#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Podgląd ruchomych banerów i kręcących się ikon sklepu bez Studio: prawdziwy RobuxBaner.luau na namiastce GUI (narzedzia/podglad), obrazki z dysku.
PYTHONUTF8=1 python -B swiat/sklep_baner/podglad.py --plansza <plik.png> kula|grupa|midas|filmy [--czasy 0,0.5,1] [--roz 936x128] [--skala 1] [--napis]
PYTHONUTF8=1 python -B swiat/sklep_baner/podglad.py --film <plik.mp4> kula|grupa|midas|wszystko [--sek 12] [--fps 30] [--roz 936x128] [--napis]
PYTHONUTF8=1 python -B swiat/sklep_baner/podglad.py --okno <plik.mp4> [--zakladki orbs:6,strike:7,packs:5,free:6] [--fps 30] [--tlo obraz.jpg]     całe okno sklepu w ruchu, tak jak w grze (stan bierze z narzedzia/podglad/sklep_scena.luau)
PYTHONUTF8=1 python -B swiat/sklep_baner/podglad.py --sprawdz     ruch jest funkcją czasu, nic nie przeskakuje, przy wyłączonych animacjach wszystko stoi, ile jest elementów"""
import json, os, subprocess, sys, tempfile
from multiprocessing import Pool
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(C11, "narzedzia", "podglad"))
import podglad_ekranu as E  # noqa: E402
WYS = {"kula": 128, "midas": 224, "grupa": 168}
NISKI = 0x4000 if os.name == "nt" else 0


def kod(scena):
    rbx = E.tekst(os.path.join(E.TU, "rbx.luau"))
    out = [rbx[:rbx.index("---------------------------------------------------------------- siatki")], E.tekst(os.path.join(E.TU, "gui.luau")), 'local CR = Instance.new("Folder", RS) CR.Name = "Crycket"']
    for n in ("Atlas", "Grafiki", "AtlasSklep", "AtlasSklep2"):
        out.append('modul(CR, "%s", function(script)\n%s\nend)' % (n, E.tekst(os.path.join(E.ZR, "wspolne", n + ".luau"))))
    out.append('local INT = Instance.new("Folder", RS) INT.Name = "Interfejs"')
    for n in ("Baza", "RobuxBaner"):
        out.append('modul(INT, "%s", function(script)\n%s\nend)' % (n, E.tekst(os.path.join(E.ZR, "klient", "Interfejs", n + ".luau"))))
    out.append('''local Baner, B = require(INT.RobuxBaner), require(INT.Baza)
local function pole(w, h) EKRAN.w, EKRAN.h = w, h local g = Instance.new("ScreenGui") g.Name, g.Parent = "Proba", PG return g end
''' + scena)
    return "\n".join(out)


def uruchom(scena):
    with tempfile.TemporaryDirectory() as tmp:
        p = os.path.join(tmp, "baner.luau")
        open(p, "w", encoding="utf-8").write(kod(scena))
        r = subprocess.run([E.luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=600, creationflags=NISKI)
    if r.returncode or r.stderr:
        sys.exit("BŁĄD: " + (r.stderr or r.stdout)[-1800:])
    return r.stdout.splitlines()


def linie(tekst):  # kolejne zdjęcia prosto z luau, bez trzymania wszystkich w pamięci
    with tempfile.TemporaryDirectory() as tmp:
        p, b = os.path.join(tmp, "okno.luau"), os.path.join(tmp, "bledy.txt")
        open(p, "w", encoding="utf-8").write(tekst)
        with open(b, "w") as zle:
            r = subprocess.Popen([E.luau(), p], stdout=subprocess.PIPE, stderr=zle, text=True, encoding="utf-8", creationflags=NISKI)
            for l in r.stdout:
                if l.startswith("Z|"):
                    yield l
                else:
                    print(l, end="")
            r.wait()
        if r.returncode:
            sys.exit("BŁĄD: " + open(b, encoding="utf-8", errors="replace").read()[-1500:])


def kadr(co):  # jedna klatka okna 1280 × 720, rysowana w podwójnej wielkości
    linia, tlo = co
    _, _, w, h, j = linia.split("|", 4)
    w, h = int(w), int(h)
    E.S = 2
    im = E.tlo_gry(2 * w, 2 * h, tlo)
    for k in json.loads(j):
        E.rysuj(im, k)
    return im.convert("RGB").resize((w, h), Image.LANCZOS).tobytes()


def okno(plik, zakladki, fps, tlo):
    stan = E.tekst(os.path.join(E.TU, "sklep_scena.luau"))
    scena = stan[:stan.index('if CO == "wszystko"')] + '''
od(PC) Interfejs.ekran("") Interfejs.ekran("lobby") stan({ kule = 3 }) ruch(20)
r:otworz("orbs") ruch(60)
for _, z in { %s } do
	r:_przejdz(z[1])
	for _ = 1, z[2] * %d do ruch(%d) zdjecie(z[1]) end
end''' % (", ".join('{ "%s", %s }' % tuple(q.split(":")) for q in zakladki.split(",")), fps, 60 // fps)
    with tempfile.TemporaryDirectory() as tmp:
        p = os.path.join(tmp, "scena.luau")
        open(p, "w", encoding="utf-8").write(scena)
        kod_ = E.sklej(p)
    ile = 0
    with Pool(2) as pula:
        ff = koder(plik, (1280, 720), fps)
        for b in pula.imap(kadr, ((l, tlo) for l in linie(kod_)), 4):
            ff.stdin.write(b)
            ile += 1
        ff.stdin.close()
        ff.wait()
    print("film: %d klatek, %d KB" % (ile, os.path.getsize(plik) // 1024))


def koder(plik, roz, fps):
    return subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % roz, "-r", str(fps), "-i", "-", "-c:v", "libx264", "-preset", "slow", "-crf", "17", "-pix_fmt", "yuv420p", "-movflags", "+faststart", plik],
                            stdin=subprocess.PIPE, creationflags=NISKI)


def rysuj(linia, skala, tlo=(40, 26, 84)):
    _, nazwa, w, h, j = linia.split("|", 4)
    E.S = skala
    im = Image.new("RGBA", (int(w) * skala, int(h) * skala), tlo + (255,))
    for k in json.loads(j):
        E.rysuj(im, k)
    return nazwa, im.convert("RGB")


SCENY = {
    "baner": '''local g = pole(%(w)d, %(h)d)
local b = Baner.nowy(g, "%(r)s", %(w)d, %(h)d, { napis = %(napis)s })
for _, t in { %(t)s } do b:klatka(t) zrzut(("%%.2f"):format(t), { g }) end''',
    "filmy": '''local g = pole(760, 200)
local f = {}
for i, n in { "kula", "kapitan", "moneta", "piorun", "iskra" } do f[i] = Baner.film(g, n, { Position = UDim2.fromOffset(({ 80, 240, 350, 420, 480 })[i], 100) }) end
for i, n in { "moneta", "piorun" } do table.insert(f, Baner.film(g, n, { Position = UDim2.fromOffset(470 + 100 * i, 100), Razy = 3 })) end
for _, t in { %(t)s } do for _, x in f do x:klatka(t) end zrzut(("%%.2f"):format(t), { g }) end''',
    # wszystkie banery jeden pod drugim; kula tak, jak stawia ją sklep
    "wszystko": '''local g = pole(936, 536)
local b = {}
for i, w in { { "kula", 0, 128 }, { "midas", 136, 224 }, { "grupa", 368, 168 } } do b[i] = Baner.nowy(g, w[1], 936, w[3], { napis = %(napis)s }) b[i].dom.Position = UDim2.fromOffset(0, w[2]) end
b[4] = Baner.film(g, "kula", { ZIndex = 5 })
for _, t in { %(t)s } do for _, x in b do x:klatka(t) end b[4].n.Position = UDim2.fromOffset(468, 62 + 4 * math.sin(t * 1.9)) zrzut(("%%.2f"):format(t), { g }) end''',
}
SPRAWDZ = '''
local zle = 0
local function blad(...) zle += 1 if zle < 30 then print("ŹLE", ...) end end
local function stan(b) -- wszystko, co widać: miejsce, wielkość, klatka, krycie
	local w = {}
	for i, n in b.dom:GetChildren() do
		local p, s, r = n.Position, n.Size, n.ImageRectOffset
		w[i] = { n = n.Name, x = p.X.Offset - n.AnchorPoint.X * s.X.Offset, y = p.Y.Offset - n.AnchorPoint.Y * s.Y.Offset, w = s.X.Offset, h = s.Y.Offset, k = if r then r.X * 5000 + r.Y else 0, a = if not n.Visible then 0 elseif n.Image then 1 - n.ImageTransparency else 1 }
	end
	return w
end
local function opis(w) local o = {} for i, e in w do o[i] = if e.a > 0 then ("%s %.1f %.1f %.1f %.1f %d %.3f"):format(e.n, e.x, e.y, e.w, e.h, e.k, e.a) else "-" end return table.concat(o, "|") end
local GS = game:GetService("GuiService")
for _, r in { "kula", "midas", "grupa" } do
	for _, m in { { 936, ({ kula = 128, midas = 224, grupa = 168 })[r] }, { 936, 392 }, { 600, 128 }, { 420, 200 } } do
		local W, H = m[1], m[2]
		local g = pole(W, H)
		local b = Baner.nowy(g, r, W, H, { napis = W > 900 and H > 300 })
		local ost, ile, skok, widac = nil, 0, 0, 0
		for i = 0, 30 * 40 do
			b:klatka(i / 30 + 1e-6)
			local w = stan(b)
			local teraz = 0
			for j, e in w do
				local widoczny = e.a > 0 and e.x < W and e.y < H and e.x + e.w > 0 and e.y + e.h > 0
				if widoczny then teraz += 1 end
				local o = ost and ost[j]
				if o and widoczny and o.a > 0 and o.x < W and o.y < H and o.x + o.w > 0 and o.y + o.h > 0 and e.n ~= "film_iskra" then
					local d = math.max(math.abs(e.x + e.w / 2 - o.x - o.w / 2), math.abs(e.y + e.h - o.y - o.h))
					skok = math.max(skok, d)
					if d > (if e.n:find("lapa") then 20 else 14) then blad(r, W, H, e.n, "skok o", d, "w", i / 30) end
					if math.abs(e.a - o.a) > (if r == "midas" and e.n == "b_kula_blask" then 0.25 else 0.12) and not e.n:find("tlo") then blad(r, W, H, e.n, "krycie skacze", o.a, e.a, "w", i / 30) end
				end
			end
			widac = math.max(widac, teraz)
			ost = w
		end
		-- ta sama chwila po innej drodze daje ten sam obraz
		for _, t in { 0, 3.21, 17.7, 1000.4 } do
			b:klatka(t) local a = opis(stan(b))
			b:klatka(t + 55.5) b:klatka(1.1) b:dopasuj(700, 300) b:dopasuj(W, H) b:klatka(t)
			if opis(stan(b)) ~= a then blad(r, W, H, "zależy od drogi", t) end
			local c = Baner.nowy(g, r, W, H, { napis = W > 900 and H > 300 }) c:klatka(t)
			if opis(stan(c)) ~= a then blad(r, W, H, "nowy baner inny niż stary", t) end
			c:usun()
		end
		GS.ReducedMotionEnabled = true
		b:klatka(5) local a = opis(stan(b)) for i = 1, 300 do b:klatka(5 + i / 30) if opis(stan(b)) ~= a then blad(r, "rusza się mimo wyłączonych animacji") break end end
		GS.ReducedMotionEnabled = false
		-- nic nie zostaje puste: tło i warstwy sięgają obu brzegów
		b:klatka(2)
		for _, n in b.dom:GetChildren() do if n.Name:find("niebo") or n.Name:find("tlo") or n.Name:find("trawa") then local x, w = n.Position.X.Offset, n.Size.X.Offset if x > 0.01 or x + w < W - 0.01 then blad(r, W, H, n.Name, "nie sięga brzegu", x, x + w) end end end
		print(("%s %d × %d: elementów %d, naraz widać %d, największy krok %.1f"):format(r, W, H, #b.dom:GetChildren(), widac, skok))
		b:usun()
		if #g:GetChildren() > 0 then blad(r, "usun() coś zostawia") end
	end
end
for _, n in { "kula", "moneta", "piorun", "kapitan", "iskra" } do
	local g = pole(200, 200)
	local f = Baner.film(g, n, {})
	local a, w = f.a, {}
	for i = 0, a.klatek * 3 - 1 do f:klatka((i + 0.5) / a.fps) local r = f.n.ImageRectOffset w[r.X .. "," .. r.Y] = (w[r.X .. "," .. r.Y] or 0) + 1 end
	local ile = 0 for _, q in w do ile += 1 if q ~= 3 then blad("film", n, "klatka pokazana", q, "razy zamiast 3") end end
	if ile ~= a.klatek then blad("film", n, "klatek", ile, "zamiast", a.klatek) end
	print(("film %s: %d klatek, %.2f s, %d × %d"):format(n, a.klatek, a.klatek / a.fps, f.n.Size.X.Offset, f.n.Size.Y.Offset))
end
print(if zle == 0 then "DOBRZE" else "BŁĘDÓW: " .. zle)'''


def main():
    a = sys.argv[1:]
    op = {"--czasy": None, "--roz": None, "--skala": "1", "--sek": "12", "--fps": "30", "--kol": "1", "--zakladki": "orbs:6,strike:7,packs:5,free:6", "--tlo": None}
    for k in list(op):
        if k in a:
            i = a.index(k)
            op[k] = a[i + 1]
            del a[i:i + 2]
    napis = "--napis" in a
    a = [x for x in a if x != "--napis"]
    if a == ["--sprawdz"]:
        w = uruchom(SPRAWDZ)
        print("\n".join(w))
        sys.exit(w[-1] != "DOBRZE")
    if a[0] == "--okno":
        return okno(a[1], op["--zakladki"], int(op["--fps"]), op["--tlo"])
    tryb, plik, co = a
    if co in WYS:
        w, h = map(int, (op["--roz"] or "936x%d" % WYS[co]).split("x"))
        scena, dane = SCENY["baner"], dict(w=w, h=h, r=co, napis=str(napis).lower())
    else:
        scena, dane = SCENY[co], dict(napis=str(napis).lower())
    sk = int(op["--skala"])
    if tryb == "--plansza":
        dane["t"] = op["--czasy"] or "0, 0.5, 1, 1.5, 2, 2.5"
        kl = [rysuj(l, sk) for l in uruchom(scena % dane) if l.startswith("Z|")]
        W, H, kol = kl[0][1].width + 6, kl[0][1].height + 6, int(op["--kol"])
        pl = Image.new("RGB", (W * kol, H * -(-len(kl) // kol)), (255, 255, 255))
        for i, (n, im) in enumerate(kl):
            ImageDraw.Draw(im).text((4, 2), n, fill=(255, 255, 255))
            pl.paste(im, (i % kol * W, i // kol * H))
        pl.save(plik)
        print(pl.size)
        return
    fps, sek = int(op["--fps"]), float(op["--sek"])
    dane["t"] = ", ".join("%.5f" % (i / fps + 1e-6) for i in range(int(sek * fps)))
    p, ile = None, 0
    for l in uruchom(scena % dane):
        if not l.startswith("Z|"):
            continue
        im = rysuj(l, sk)[1]
        im = im.crop((0, 0, im.width // 2 * 2, im.height // 2 * 2))
        if p is None:
            p = koder(plik, im.size, fps)
        p.stdin.write(im.tobytes())
        ile += 1
    p.stdin.close()
    p.wait()
    print("film: %d klatek, %d KB" % (ile, os.path.getsize(plik) // 1024))


if __name__ == "__main__":
    main()
