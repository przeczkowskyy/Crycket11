"""Podgląd i testy otwierania ROYAL ORB (zrodla/klient/KulaKrola.luau) poza Studio.
python -B narzedzia/podglad/podglad_kuli.py <plansza.jpg> <zestaw> [zestaw ...] [--co 0.5] [--od 0] [--do 99] [--chwile 1.2,3.5] [--roz 640x360] [--kol 5] [--razy 1] [--spokojnie 1] [--film plik.mp4] [--klatki 30] [--kam x,y,z,cx,cy,cz,kąt]
    zestaw: zwierzaki po przecinku (panda, pingwin, wilk, gryf, pegaz, kitsune) albo liczba kul (5, 10: stały przykładowy wynik); „+3”: tyle kul zostaje; „!” na końcu: bez zjazdu sali (OPEN AGAIN)
    szer: szerokość jednego obrazka na planszy;  chwile: tylko te sekundy; mogą być od nazwanego miejsca osi czasu, na przykład kwiat+0.2,siada+0.1,koniec; razy 2: wygładzanie krawędzi (film i plansze do pokazania)
    --ekran tel | pc | pad | tablet | waski: na tym prawdziwy ekran gry (nazwa, rzadkość, zarobek, SKIP, przyciski) w wielkości tego urządzenia; film: wszystkie zestawy po kolei, H.264
python -B narzedzia/podglad/podglad_kuli.py --test <folder poza repo> [budowa|sceny|przerwy|ekran]     bez nazwy: wszystkie po kolei; kod wyjścia 0, gdy wszystko dobrze
Potrzebny node, ffmpeg (film) i program luau (narzedzia/bin)."""
import json, os, re, shutil, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_ekranu as E
import podglad_kapsuly as K
KLIENT = os.path.join(K.ZR, "klient")
MODULY = {"RS/" + n: os.path.join(KLIENT, n + ".luau") for n in ("KulaKrola", "KulaKrolaSiatki", "KulaKrolaCzas", "KulaKrolaGesty", "KulaKrolaDane")}
WYNIKI = {  # stałe przykłady: wynik ułożony ręcznie, nic tu nie losuje
    "5": "panda,pingwin,panda,wilk,gryf",
    "10": "panda,pingwin,panda,wilk,panda,pingwin,pingwin,panda,gryf,pegaz",
}
EKRANY = {"tel": (667, 375, True, False), "tel2": (844, 390, True, False), "pc": (1280, 720, False, False), "pad": (1280, 720, False, True), "tablet": (1024, 768, True, False), "waski": (375, 667, True, False)}
DOCHOD = "{ panda = 40e3, pingwin = 90e3, wilk = 250e3, gryf = 800e3, pegaz = 2.4e6, kitsune = 9e6 }"
PRZED = '''
uslugi.GuiService = nowy("GuiService")
uslugi.GuiService.ReducedMotionEnabled = %s
do
	local l = uslugi.Lighting -- tak ustawia je gra (default.project.json)
	l.Ambient, l.OutdoorAmbient, l.Brightness = Color3.fromRGB(158, 146, 168), Color3.fromRGB(158, 146, 168), 1.35
	workspace.CurrentCamera.CFrame, workspace.CurrentCamera.FieldOfView = CFrame.new(0, 10, 30), 50
	workspace.CurrentCamera.ViewportSize = { X = %d, Y = %d }
end
'''
SCENA = '''
local KK, Czas, Kat, Of = require(wezel("RS/KulaKrola")), require(wezel("RS/KulaKrolaCzas")), require(wezel("RS/Crycket/Katalog")), require(wezel("RS/Crycket/Oferta"))
local DOCHOD = %(dochod)s
KK.przygotuj()
if not KK.gotowe() then error("sala nie powstala") end
print("SIATKI", LICZ.siatki, "trojkaty", LICZ.trojkaty)
local nr = 0
for sc, zestaw in { %(zestawy)s } do
	local w = {}
	for i, id in zestaw.z do w[i] = { uid = i, id = id, dochod = DOCHOD[id] } end
	local napis, k = "", nil
	k = KK.graj({ zwierzaki = w, zostalo = zestaw.zostalo, wjazd = zestaw.wjazd, napis = function(co, d)
		if EKRAN then
			local a = {}
			for n, v in d or {} do table.insert(a, n .. "=" .. tostring(v)) end
			print(("N|%%d|%%.5f|%%s|%%s"):format(sc, if k then k.t else 0, co, table.concat(a, ",")))
		end
		if co == "wypadl" then napis = Kat.RZADKOSCI[Of.wg.PETY[d.id].rzadkosc].nazwa:upper() .. "~" .. Of.wg.PETY[d.id].nazwa .. "~" .. tostring(d.dochod) .. "/s" elseif co == "schowaj" then napis = "" elseif co == "grupa" then napis = "ALL~" .. d.suma .. "/s" end
	end, dzwiek = function(co, n) print(("DZWIEK %%.2f %%s %%s"):format(if k then k.t else 0, co, tostring(n))) end })
	local p = k.p
	local os_ = {}
	for _, n in { "stoi", "slup", "kula", "wzlot", "cisza", "kwiat", "siada", "korona", "gest", "grupa", "koniec", "akt" } do if p[n] then table.insert(os_, n .. " " .. ("%%.2f"):format(p[n])) end end
	for i, s in p.serce do table.insert(os_, ("serce%%d %%.2f"):format(i, s)) end
	if EKRAN then print(("X|%%d|%%.5f"):format(sc, p.koniec)) end
	print("OS " .. zestaw.nazwa .. ": " .. table.concat(os_, ", "))
	local chw = {}
	for _, c in { %(chwile)s } do
		local n, d = string.match(c, "^([%%a]+%%d*)([%%+%%-]?[%%d%%.]*)$")
		local baza = if n then (p[n] or p.serce[tonumber(string.match(n, "^serce(%%d)$") or "0")]) else 0
		local t = if n then (baza and baza + (tonumber(d) or 0)) else tonumber(c)
		if t then table.insert(chw, t) end
	end
	if #chw == 0 then for t = %(od)s, math.min(%(do)s, p.koniec + %(ogon)s), %(co)s do table.insert(chw, t) end end
	table.sort(chw)
	local t = 0
	local naj, najC = { 0, 0, 0 }, { 0, 0, 0 }
	for _, cel in chw do
		while t < cel - 1e-6 do
			local d = math.min(1 / 60, cel - t)
			t += d
			k:ustaw(d)
		end
		local cz, tr = 0, 0
		for _, x in KK.dom():GetDescendants() do
			if x:IsA("BasePart") and x.Transparency < 0.985 then
				local e = rawget(x, "_em")
				cz, tr = cz + 1, tr + (if e then #e.em.t else 12)
			end
		end
		if tr > naj[2] then naj = { cz, tr, t } end
		if cz > najC[1] then najC = { cz, tr, t } end
		nr += 1
		print("KL|" .. nr .. "|" .. zestaw.nazwa .. "|" .. ("%%.2f"):format(t) .. "|" .. napis .. "|" .. cz .. " cz, " .. math.floor(tr / 100) / 10 .. " tys.")
		local l, cc, a = uslugi.Lighting, k.cc, {}
		for _, x in KK.dom():GetDescendants() do if x.ClassName == "PointLight" then local q = x.Parent.Position table.insert(a, ("%%.3f %%.3f %%.3f %%.2f %%.3f %%.3f %%.3f %%.3f"):format(q.X, q.Y, q.Z, x.Range, x.Brightness, x.Color.R, x.Color.G, x.Color.B)) end end
		print(("S|%%.4f %%.4f %%.4f|%%.3f|%%.4f %%.4f %%.4f %%.4f %%.4f %%.4f|%%s"):format(l.Ambient.R, l.Ambient.G, l.Ambient.B, l.Brightness, cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor.R, cc.TintColor.G, cc.TintColor.B, table.concat(a, ";")))
		local cf, fov = k:kamera()
		local kam = { %(kam)s } -- własny kadr do oglądania z bliska: miejsce, cel, kąt (układ sali)
		if EKRAN then
			local e = {}
			for i, x in k:etykiety() do e[i] = ("%%d,%%s,%%.3f,%%d,%%.4f,%%.4f,%%.4f,%%.4f"):format(x.i, x.id, x.dochod, x.klasa, x.od, x.p.X, x.p.Y, x.p.Z) end
			local c = { cf:GetComponents() }
			for i, v in c do c[i] = ("%%.6f"):format(v) end
			print(("K|%%d|%%d|%%.5f|%%s|%%.4f|%%s"):format(sc, nr, t, table.concat(c, " "), fov, table.concat(e, ";")))
		end
		if kam[7] then cf, fov = KK.BAZA * CFrame.lookAt(Vector3.new(kam[1], kam[2], kam[3]), Vector3.new(kam[4], kam[5], kam[6])), kam[7] end
		zrzut({ KK.dom() }, nr, cf, fov)
	end
	print(("  NAJWIECEJ trojkatow w %%.2f s: %%d (czesci %%d); czesci w %%.2f s: %%d (trojkatow %%d)"):format(naj[3], naj[2], naj[1], najC[3], najC[1], najC[2]))
	k:usun()
end
'''


def zestawy(l):
    w = []
    for z in l:
        wjazd = not z.endswith("!")
        z, _, zost = z.rstrip("!").partition("+")
        n = WYNIKI.get(z, z)
        w.append('{ nazwa = "%s", wjazd = %s, zostalo = %d, dochod = %s, z = { %s } }' % (z, str(wjazd).lower(), int(zost or 0), DOCHOD, ", ".join('"%s"' % x for x in n.split(","))))
    return ", ".join(w)


def interfejs(dane, zest, urz, tmp):  # → { nr klatki: warstwy ekranu }
    kod = "local DANE = [==[\n%s]==]\nlocal SCENY = { %s }\nlocal URZ = { %d, %d, %s, %s }\n" % ((dane, zestawy(zest)) + urz[:2] + tuple(str(b).lower() for b in urz[2:]))
    p = os.path.join(tmp, "_scena.luau")
    open(p, "w", encoding="utf-8", newline="\n").write(kod + E.tekst(os.path.join(TU, "kula_ekran.luau")))
    s, d = os.path.join(tmp, "_e.luau"), os.path.join(tmp, "_e.txt")
    open(s, "w", encoding="utf-8", newline="\n").write(E.sklej(p))
    b = P.luau(s, d, 900)
    if b:
        print("BLAD ekranu", b[:2500])
    w = {}
    for l in open(d, encoding="utf-8"):
        if l.startswith("Z|"):
            _, n, _, _, j = l.split("|", 4)
            w[int(n)] = j
        elif l.strip():
            print(l.rstrip()[:400])
    return w


def naloz(ppm, warstwy, urz):  # ekran gry na klatce sali
    im = E.tlo_gry(urz[0] * E.S, urz[1] * E.S, ppm)
    for k in json.loads(warstwy):
        E.rysuj(im, k)
    return im.convert("RGB")


def rysownik(d, out, roz, razy, procesy=1):
    pr = [subprocess.Popen(["node", os.path.join(TU, "maluj_kula.js"), d, out, str(roz[0]), str(roz[1]), str(razy), "%d:%d" % (i, procesy)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8") for i in range(procesy)]
    for p in pr:
        o = p.communicate()[0]
        for l in o.splitlines():
            if l.strip() and not re.match(r"(DZWIEK|OS |SIATKI|  NAJWIECEJ|KL\\|)", l):
                print(l[:300])


def film(plik, klatki, fps, roz):  # klatki: ścieżki PPM albo obrazy po kolei
    w, h = roz
    f = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (w, h), "-r", str(fps), "-i", "-", "-vf", "crop=%d:%d:0:0" % (w // 2 * 2, h // 2 * 2), "-c:v", "libx264", "-crf", "19", "-preset", "slow", "-pix_fmt", "yuv420p", "-movflags", "+faststart", plik], stdin=subprocess.PIPE)
    for k in klatki:
        f.stdin.write((k if isinstance(k, Image.Image) else Image.open(k).convert("RGB")).tobytes())
    f.stdin.close()
    f.wait()
    print("film", plik, os.path.getsize(plik) // 1024, "KB")


def scena(a):
    op = {"--co": "0.5", "--od": "0", "--do": "99", "--chwile": "", "--roz": "640x360", "--kol": "5", "--razy": "1", "--spokojnie": "0", "--film": "", "--klatki": "30", "--procesy": "2", "--podpis": "1", "--kam": "", "--ekran": "", "--szer": "0"}
    for k in list(op):
        if k in a:
            i = a.index(k)
            op[k] = a[i + 1]
            del a[i:i + 2]
    plik, zest = os.path.abspath(a[0]), a[1:]
    urz = EKRANY.get(op["--ekran"])
    if urz:
        E.S = 2 if urz[1] < 500 or urz[0] < 500 else 1  # telefon ma kilka pikseli na punkt
        op["--roz"], op["--podpis"] = "%dx%d" % (urz[0] * E.S, urz[1] * E.S), "0"
    roz = tuple(map(int, op["--roz"].split("x")))
    if op["--film"]:
        op["--co"], op["--podpis"] = "1/%s" % op["--klatki"], "0"
    out = tempfile.mkdtemp(dir=os.path.dirname(plik))
    s = K.sklej(SCENA % {"zestawy": zestawy(zest), "chwile": ", ".join('"%s"' % c for c in op["--chwile"].split(",") if c), "dochod": DOCHOD, "od": op["--od"], "do": op["--do"], "co": op["--co"], "kam": op["--kam"], "ogon": "1.2" if op["--film"] else "0.01"},
                PRZED % (("true" if op["--spokojnie"] == "1" else "false",) + roz) + "local EKRAN = %s\n" % ("true" if urz else "false"), MODULY)
    p, d = os.path.join(out, "_k.luau"), os.path.join(out, "_k.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    t0 = time.time()
    b = P.luau(p, d, 900)
    if b:
        print("BLAD", b[:2500])
    kl, dane = [], []
    for l in open(d, encoding="utf-8"):
        if l.startswith("KL|"):
            kl.append(l.rstrip("\n").split("|")[1:])
        elif l[:2] in ("K|", "N|", "X|"):
            dane.append(l)
        elif l[:2] not in ("M|", "P|", "B|", "F|", "E|", "I|", "S|"):
            print(l.rstrip()[:600])
    t1 = time.time()
    rysownik(d, out, roz, int(op["--razy"]), int(op["--procesy"]))
    pliki = [os.path.join(out, "k%04d.ppm" % int(k[0])) for k in kl]
    if urz:
        war = interfejs("".join(dane), zest, urz, out)
        pliki = (naloz(f, war[int(k[0])], urz) for f, k in zip(pliki, kl))  # po jednej, bo film ma ich setki
    if op["--film"]:
        film(op["--film"], pliki, int(op["--klatki"]), roz)
    else:
        ims, kto, kol = [], None, int(op["--kol"])
        maly = (int(op["--szer"]), round(int(op["--szer"]) * roz[1] / roz[0]))
        c = ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Bold.ttf"), max(9, roz[1] // 26))
        for (nr, nazwa, t, nap, ile), f in zip(kl, pliki):
            if isinstance(f, str) and not os.path.exists(f):
                continue
            im = f if isinstance(f, Image.Image) else Image.open(f).convert("RGB")
            if int(op["--szer"]):
                im = im.resize(maly, Image.LANCZOS)
            if op["--podpis"] == "1":
                r = ImageDraw.Draw(im)
                r.text((6, roz[1] - 6), "%s %s  %s" % (nazwa[:24], t, ile), font=c, fill="white", stroke_width=2, stroke_fill="black", anchor="ls")
                if nap:
                    r.text((roz[0] - 6, roz[1] - 6), nap.replace("~", " "), font=c, fill="#ffe680", stroke_width=2, stroke_fill="black", anchor="rs")
            if nazwa != kto or len(ims[-1]) >= kol:
                ims.append([])
            kto = nazwa
            ims[-1].append(im)
        if ims:
            roz = ims[0][0].size
            A = Image.new("RGB", (max(map(len, ims)) * roz[0], len(ims) * roz[1]))
            for j, w in enumerate(ims):
                for i, im in enumerate(w):
                    A.paste(im, (i * roz[0], j * roz[1]))
            A.save(plik, quality=90)
            print("plansza", plik, A.size)
    shutil.rmtree(out, ignore_errors=True)
    print("luau %.1f s, rysowanie %.1f s" % (t1 - t0, time.time() - t1))


def test(a):
    out, zle = os.path.abspath(a[0]), 0
    os.makedirs(out, exist_ok=True)
    for co in a[1:] or ("budowa", "sceny", "przerwy", "ekran"):
        p, d = os.path.join(out, "kula_%s.luau" % co), os.path.join(out, "kula_%s.txt" % co)
        if co == "ekran":
            kod = E.sklej(os.path.join(TU, "kula_ekran_test.luau"))
        else:
            zegar = E.tekst(os.path.join(TU, "test_kapsuly.luau")).split("--#MODULY#--")[0]  # zegar, wątki i liczenie instancji są wspólne z testami kapsuły
            przed, kod = E.tekst(os.path.join(TU, "kula_test.luau")).split("--#MODULY#--")
            kod = K.sklej('local CO = "%s"\n%s' % (co, kod), PRZED % ("false", 1280, 720) + zegar + przed, MODULY)
        open(p, "w", encoding="utf-8", newline="\n").write(kod)
        t = time.time()
        b = P.luau(p, d, 900)
        o = E.tekst(d)
        dobrze = not b and "WSZYSTKO DOBRZE" in o
        print("%s (%.0f s)\n%s" % (co, time.time() - t, o[-3500:].rstrip()))
        if b:
            print("BLAD", b[:2500])
        zle += not dobrze
    sys.exit(1 if zle else 0)


if __name__ == "__main__":
    a = sys.argv[1:]
    test(a[1:]) if len(a) > 1 and a[0] == "--test" else scena(a) if len(a) > 1 and not a[0].startswith("--") else print(__doc__)
