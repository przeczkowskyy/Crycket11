"""Podgląd otwierania kapsuły poza Studio (bez poświaty i lamp) oraz testy sceny i zagród. Na boisku strefy stoi jej bramkarz; piłka leży w siatce,
a kamera rusza tam, gdzie kończy ją skill. Na kadrach są czarne pasy, napis losowania (przybliżenie tego, co rysuje Interfejs/Pokaz) i przygaszenie krainy (ColorCorrection).
Pod planszą wypisuje oś czasu sceny i najgorętszą chwilę: ile części i trójkątów ma wtedy sama scena, bez boiska i bramkarza.
python -B narzedzia/podglad/podglad_kapsuly.py <plansza.jpg poza repo> <strefa> <zwierzak:wariant:wielkość> [...] [--co 0.3] [--od 0] [--do 30] [--bram 1] [--panel 0] [--roz 480x270] [--kol n] [--podpis 1] [--popis 1] [--koniec 0] [--chwile 1.2,3.5] [--film plik.mp4] [--wzrost 1.6]
    jeden wiersz planszy na zwierzaka; sekretne (aksolotl, kapibara, zacmienie, flaming, leniwiec, motyl) i bohaterowie filmu (dwojka, dama, jedynka, dziewiatka) nie mają krainy: kapsuła jest ze <strefa>, wariant i wielkość podstawiają się same; bram 0: scena bez bramkarza; panel 1: kamera rusza zza kotka na środku boiska, jak z panelu admina; wzrost: bramkarz w innej skali niż w grze (1.6), do sprawdzania scen, w których ktoś go nosi; popis 1: tylko własny ruch zwierzaka na końcu sceny (bez --od i --do); koniec 0.4: po jednym kadrze na zwierzaka, tyle sekund przed jego zniknięciem (porównanie wielkości, razem z --kol 4); chwile: tylko te sekundy popisu (czas `u` z tabeli POPIS); film: 30 klatek na sekundę zamiast planszy, najlepiej z --popis 1 i --roz 667x375 (akt trwa wtedy ok. minuty)
python -B narzedzia/podglad/podglad_kapsuly.py --test <folder poza repo> [sceny|pozne|klasy|popisy|poczatek|kadry|zagrody] [kadry i popisy: strefy po przecinku; sceny, klasy i początek: numer części, na przykład 1/8]
python -B narzedzia/podglad/podglad_kapsuly.py --po-golu <folder poza repo> <obrona> [strzał] [x,z gracza]   gdzie po golu są piłka, bramkarz i kamera: gotowy wiersz do K (niżej) i PO_GOLU (test_kapsuly.luau)
Potrzebny node i program luau (narzedzia/bin)."""
import os, subprocess, sys, tempfile, time
import numpy as np
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
ZR = os.path.dirname(P.P)
RAMA = '''
local function puste() return { _ui = true } end
local ustawPole = I.__newindex
I.__newindex = function(s, k, v) if type(v) == "table" and rawget(v, "_ui") then s._p[k] = v else ustawPole(s, k, v) end end
local UDim2 = { new = puste, fromScale = puste, fromOffset = puste }
local UDim, Rect, Font, NumberSequenceKeypoint, ColorSequenceKeypoint = { new = puste }, { new = puste }, { new = puste, fromEnum = puste, fromName = puste }, { new = puste }, { new = puste }
function Obiekt.IsDescendantOf(s, r)
	local p = s.Parent
	while p and p ~= r do p = p.Parent end
	return p ~= nil
end
for _, n in { "Players", "TweenService", "HttpService", "SoundService" } do uslugi[n] = nowy(n) end
local WEZLY = {}
local function wezel(sc)
	if WEZLY[sc] then return WEZLY[sc] end
	local r, n = string.match(sc, "^(.*)/([^/]+)$")
	local w = { _sc = sc, Name = n or sc }
	WEZLY[sc] = w
	local function dziecko(_, k) return if DRZEWO[sc .. "/" .. k] then wezel(sc .. "/" .. k) else nil end
	w.WaitForChild = function(s, k) return dziecko(s, k) or error("brak modułu " .. sc .. "/" .. k, 2) end
	w.FindFirstChild = dziecko
	return setmetatable(w, { __index = function(_, k)
		if k == "Parent" then return if r and r ~= "" then wezel(r) else nil end
		return dziecko(nil, k)
	end })
end
uslugi.ReplicatedStorage = wezel("RS")
local WCZ = {}
local function require(w)
	local sc = w._sc
	if WCZ[sc] == nil then WCZ[sc] = (MOD[sc] or error("brak modułu " .. sc))(w) end
	return WCZ[sc]
end
'''


def moduly():
    w = {}
    for baza, d in (("RS/Pojedynek/Wspolne", os.path.join(ZR, "pojedynek", "Wspolne")), ("RS/Crycket", os.path.join(ZR, "wspolne"))):
        for k, _, pl in os.walk(d):
            r = os.path.relpath(k, d).replace("\\", "/")
            sc = baza if r == "." else baza + "/" + r
            if sc.startswith("RS/Crycket/Modele"):
                continue
            for f in pl:
                if f.endswith(".luau"):
                    w[sc if f == "init.luau" else sc + "/" + f[:-5]] = os.path.join(k, f)
    for n in ("Otwieranie", "OtwieranieEfekty"):
        w["RS/" + n] = os.path.join(ZR, "klient", n + ".luau")
    w["RS/DaneKota"] = os.path.join(ZR, "pojedynek", "Ataki", "klebek", "DaneKota.luau")
    for o in ("zwykla", "twierdza", "tytan", "fala", "paszcza", "dziura", "lawina", "ronin", "wrota", "dynia", "dzwon"):
        w["RS/DaneBramkarza/" + o] = os.path.join(ZR, "pojedynek", "Obrony", o, "DaneBramkarza.luau")
    return w


def sklej(kod, przed="", podmien=None):
    m = moduly()
    m.update(podmien or {})
    out = [open(os.path.join(TU, "rbx.luau"), encoding="utf-8").read(), "local MOD, DRZEWO = {}, {}", RAMA, przed]
    sciezki = set()
    for sc, f in m.items():
        cz = sc.split("/")
        for i in range(1, len(cz) + 1):
            sciezki.add("/".join(cz[:i]))
        out.append('MOD["%s"] = function(script)\n%s\nend' % (sc, open(f, encoding="utf-8").read()))
    out.append("".join('DRZEWO["%s"] = true\n' % s for s in sorted(sciezki)))
    out.append(kod)
    return "\n".join(out)


SCENA = '''
local BD, Zw, Postac, Swiat = require(wezel("RS/Crycket/BoiskoDane")), require(wezel("RS/Crycket/Zwierzaki")), require(wezel("RS/Crycket/Postac")), require(wezel("RS/Crycket/Swiat"))
local Katalog, Wzory, L = require(wezel("RS/Crycket/Katalog")), require(wezel("RS/Crycket/Wzory")), require(wezel("RS/Pojedynek/Wspolne/Klocki"))
local Otw = require(wezel("RS/Otwieranie"))
local NR = Katalog.wg.STREFY["%(strefa)s"].nr
workspace.CurrentCamera.CFrame = CFrame.new(0, 10, 30)
Swiat.kotwicz(NR)
local tlo, koty = nowy("Folder"), nowy("Folder")
local b = require(wezel("RS/Crycket/Boisko")).nowe(tlo, "%(strefa)s")
b.pilka.m.Parent, b.cien.Parent = nil, nil
Postac.SKALA = %(wzrost)s
local br = Postac.nowa(require(wezel("RS/DaneBramkarza/" .. ({ "zwykla", "twierdza", "tytan", "fala", "paszcza", "dziura", "lawina", "ronin", "wrota", "dynia", "dzwon" })[NR])), koty, true)
local BR = BD.CF * BD.BRAMKA
Swiat.niebo(require(wezel("RS/Crycket/LobbyDane")).Z[NR]) -- w grze niebo jedzie za graczem (Swiat.ustaw), tu trzeba je postawić nad tym pasem
for _, p in Swiat.dom:GetChildren() do if p.Name == "Tarcza" then p.Color = require(wezel("RS/Pojedynek/Wspolne/Siatki")).E(p.Color) end end -- kopułę nieba maluj.js rysuje bez świecenia, więc jej wieko też (w grze oba świecą tak samo i szwu nie ma)
-- koniec skilla: { piłka, bramkarz, kamera, kąt bramkarza }, zmierzone na prawdziwych scenach
local K = ({
	{ Vector3.new(-4.07, 1.61, 1.44), Vector3.new(-1.19, 0, 1.61), Vector3.new(-13.86, 5.79, 14.95) }, -- zwykla
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(3.30, 0, -1.50), Vector3.new(-11.17, 5.67, 19.45) }, -- twierdza
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(3.50, 0, 1.50), Vector3.new(-11.57, 5.67, 19.69) }, -- tytan
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(3.80, 0, -1.50), Vector3.new(-11.57, 5.67, 19.69) }, -- fala
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(9.70, 0, 8.80), Vector3.new(-10.37, 5.67, 18.39) }, -- paszcza
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(7.90, 0, 10.00), Vector3.new(-10.46, 5.70, 22.76) }, -- dziura
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(7.10, 0, 8.80), Vector3.new(-10.37, 5.67, 19.09) }, -- lawina
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(6.50, 0, 9.85), Vector3.new(-10.17, 5.67, 17.49) }, -- ronin
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(7.20, 0, 8.40), Vector3.new(-10.36, 5.67, 18.74) }, -- wrota
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(7.10, 0, 8.80), Vector3.new(-10.36, 5.66, 19.70) }, -- dynia
	{ Vector3.new(-0.44, 0.96, -1.76), Vector3.new(7.10, 0, 9.70), Vector3.new(-10.37, 5.67, 25.49) }, -- dzwon
})[NR]
local kotek = BD.CF * CFrame.new(3, 0, 4)
local za = CFrame.lookAt((kotek * CFrame.new(0, 9, 15)).Position, (kotek * CFrame.new(0, 3.5, -6)).Position)
local kam0 = if %(panel)s == 1 then za else BR * CFrame.lookAt(K[3], Vector3.new(0.6, 2.6, 0))
local pilka = %(panel)s ~= 1 and BR * CFrame.new(K[1]) or nil
br:ustaw(BR * CFrame.new(if %(panel)s == 1 then Vector3.new(0, 0, 1.4) else K[2]) * CFrame.Angles(0, math.pi, 0), { t = 1, dt = 0.1, smutek = if %(panel)s == 1 then 0 else 1 })
local nr = 0
for _, w in { %(kto)s } do
	local dp = Katalog.wg.PETY[w[1]]
	if dp.tajny or dp.bohater then w[2], w[3] = "zwykly", dp.rozmiar end -- sekretny i bohater filmu: zawsze bez wariantu i w swojej wielkości, kapsuła z krainy podanej w poleceniu
	local wyn = { id = w[1], wariant = w[2], rozmiar = w[3], szansa = Wzory.szansa(w[1], w[2], w[3]), strefa = "%(strefa)s" }
	local nap, kl_ = "", 0
	local szept = ""
	local function barwa(k) -- napis ma barwę rzadkości, którą ten szczebel ma w tej krainie; okrzyk bohatera (-1) jest złoty
		if k == -1 then return "#ffd23c" end
		local b = if k > 0 then Katalog.RZADKOSCI[if dp.bohater then dp.rzadkosc else Wzory.rzadkosc(Wzory.kraina(wyn), k, if dp.tajny then nil else wyn.szansa)].kolor else Color3.new(1, 1, 1)
		return ("#%%02x%%02x%%02x"):format(math.round(255 * b.R), math.round(255 * b.G), math.round(255 * b.B))
	end
	local rzad = if w[2] ~= "zwykly" or w[3] ~= "normal" then "? ? ? " .. string.upper(w[1]) else string.upper(w[1])
	local wielkosc, liczba = "", ""
	local o = Otw.graj({ wynik = wyn, pilka = pilka, bramkarz = if %(bram)s == 1 then { kot = br, od = L.pozy(br), t = 3 } else nil, kamera = kam0, powrot = function() return za, 50 end, napis = function(co, d)
		local szansa = if d and d.szansa then Wzory.napisSzansy(d.szansa):upper() else ""
		if co == "tasma" then nap, kl_ = szansa, d.klasa elseif co == "licznik" then nap = szansa elseif co == "bohater" then nap, kl_ = "HERO!", Wzory.klasa(w[1], w[2], w[3]) elseif co == "okrzyk" then nap, kl_ = d or "", -1 elseif co == "szept" then szept = d or "" elseif co == "wynik" then
			liczba, kl_ = Wzory.napisPeta(w[1], w[2], w[3]):upper() .. (if dp.tajny then " CHANCE" else ""), Wzory.klasa(w[1], w[2], w[3])
			nap = if dp.bohater then liczba .. "~" .. Wzory.napisMocy(w[1]):upper() .. "~" .. dp.nazwa:upper() else liczba .. "~" .. rzad .. "~+ PAWS / SEC"
		elseif co == "rozmiar" then
			wielkosc = string.upper(d.id)
			nap = wielkosc .. "!~" .. wielkosc .. " " .. string.upper(w[1]) .. "~+ PAWS / SEC"
		elseif co == "wariant" or co == "szansa" then
			nap = (if co == "wariant" then string.upper(w[2]) .. "!" else liczba) .. "~" .. wielkosc .. " " .. (if w[2] == "zwykly" then "" else string.upper(w[2]) .. " ") .. string.upper(w[1]) .. "~+ PAWS / SEC"
		else nap = "" end
	end })
	local kr = {}
	for _, k in o.CH.kroki do table.insert(kr, ("%%.2f:%%s"):format(k.t, k.szansa)) end
	print(("SCENA %%s %%s %%s: klasa %%d, 1 in %%s, ladowanie %%.2f, otwarcie %%.2f, odsloniecie %%.2f, znika %%.2f, koniec %%.2f; kroki %%s"):format(w[1], w[2], w[3], o.klasa, tostring(wyn.szansa), o.CH.ladowanie, o.CH.otwarcie, o.CH.odsloniecie, o.CH.powrot, o.CH.koniec, table.concat(kr, " ")))
	local t, dalej = 0, true
	local kl, doK = %(od)s, %(do)s
	if %(popis)s == 1 then -- od lądowania zwierzaka prosto do jego popisu
		kl, doK = o.RAD, o.CH.powrot + %(ogon)s
		for _ = 1, 3 do o:ustaw(1 / 60) end
		o:ustaw(o.CH.odsloniecie - o.t - 0.05)
	end
	local CHW, nrCh = { %(chwile)s }, 1 -- wybrane sekundy popisu
	if CHW[1] then kl, doK = o:_kiedyP(CHW[1]), 99 end
	if %(koniec)s > 0 then kl = o.CH.powrot - %(koniec)s doK = kl + 0.04 end -- jeden kadr: gotowy zwierzak tuż przed zniknięciem
	local stoi = Vector3.new(2.2, 0, 2.4) -- Otwieranie: RZUCA
	for i, x in o.CH.wzrost do
		local kd = o.wzrost[i].kadr
		stoi += o.wzrost[i].bok
		local br_ = 6.4 / (2 * (BR * stoi - kd.p):Dot((kd.c - kd.p).Unit) * math.tan(math.rad(kd.fov / 2))) -- bramkarz ma ok. 6,4 studa
		print(("  SZCZEBEL %%s: nabiera %%.2f, wybicie %%.2f, laduje %%.2f, %%.2f -> %%.2f; na ekranie zwierzak ma %%d%%%% wysokosci, a bramkarz %%.1f%%%%; kamera %%.0f studa dalej, kat %%.0f, bramkarz stoi %%.1f, %%.1f"):format(x.id, x.z, x.g, x.u, x.k0, x.k, 50 * kd.ile, 100 * br_, kd.dal, kd.fov, stoi.X, stoi.Z))
	end
	local d = {}
	for _, x in o.CH.dzwieki do table.insert(d, ("%%.2f %%s%%s"):format(x[1], x[2], if x[3] then " " .. x[3] else "")) end
	print("  DZWIEKI " .. table.concat(d, ", "))
	local naj, najC = { 0, 0, 0 }, { 0, 0, 0 }
	while dalej do
		dalej = not o:ustaw(1 / 60)
		t = o.t
		local cz, tr = 0, 0
		for _, x in o.dom:GetDescendants() do
			if x:IsA("BasePart") and x.Transparency < 0.985 then
				local e = rawget(x, "_em")
				cz, tr = cz + 1, tr + (if e then #e.em.t - 2 else 12)
			end
		end
		if tr > naj[2] then naj = { cz, tr, t } end
		if cz > najC[1] then najC = { cz, tr, t } end
		if (dalej and t >= kl and t <= doK) then
			local cf, fov = o:kamera()
			nr += 1
			local cc = o.cc
			print("KL|" .. nr .. "|" .. w[1] .. "|" .. string.format("%%.2f", t) .. "|" .. nap .. "^" .. szept .. "|" .. barwa(kl_) .. "|" .. (o:kino() or 0) .. "|" .. (if cc and cc.Enabled then ("%%.3f %%.3f %%.3f %%.3f %%.3f %%.3f"):format(cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor.R, cc.TintColor.G, cc.TintColor.B) else ""))
			local s = {}
			for _, d in workspace._dz do if d ~= workspace.CurrentCamera then table.insert(s, d) end end
			zrzut({ tlo, koty, unpack(s) }, nr, cf, fov)
			kl += %(co)s
			if CHW[1] then
				nrCh += 1
				kl = if CHW[nrCh] then o:_kiedyP(CHW[nrCh]) else 1e9
			end
		end
	end
	print(("  NAJWIECEJ trojkatow w %%.2f s: %%d (czesci %%d); czesci w %%.2f s: %%d (trojkatow %%d); po koncu zostalo"):format(naj[3], naj[2], naj[1], najC[3], najC[1], najC[2]), #workspace:GetDescendants(), #uslugi.Lighting:GetDescendants())
end
'''


def przygas(im, cc):  # ColorCorrectionEffect: barwa, nasycenie, kontrast, jasność
    if not cc:
        return im
    j, k, n, *b = map(float, cc.split())
    a = np.asarray(im, dtype=np.float32) / 255 * np.array(b, dtype=np.float32)
    l = (a @ np.array([.30, .59, .11], dtype=np.float32))[..., None]
    a = (l + (a - l) * (1 + n) - .5) * (1 + k) + .5 + j
    return Image.fromarray((a.clip(0, 1) * 255).astype(np.uint8))


def scena(a):
    op = {"--wzrost": "1.6", "--chwile": "", "--film": "", "--koniec": "0", "--popis": "0", "--co": "0.3", "--od": "0.02", "--do": "30", "--bram": "1", "--panel": "0", "--roz": "480x270", "--kol": "0", "--podpis": "1"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    plik, strefa, kto = a[0], a[1], [k.split(":") for k in a[2:]]
    roz = tuple(map(int, op["--roz"].split("x")))
    if op["--film"]:
        op["--co"], op["--podpis"] = "0.0333333", "0"
    out = tempfile.mkdtemp(dir=os.path.dirname(os.path.abspath(plik)))
    s = sklej(SCENA % {"wzrost": op["--wzrost"], "strefa": strefa, "bram": op["--bram"], "panel": op["--panel"], "popis": op["--popis"], "koniec": op["--koniec"], "od": op["--od"], "do": op["--do"], "co": op["--co"], "chwile": op["--chwile"], "ogon": "0.6" if op["--film"] else "0.04",
                       "kto": ", ".join('{ "%s", "%s", "%s" }' % tuple((x or y) for x, y in zip(k + ["", ""], ("", "zwykly", "normal"))) for k in kto)})
    p, d = os.path.join(out, "_g.luau"), os.path.join(out, "_g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    t0 = time.time()
    b = P.luau(p, d)
    if b:
        print("BLAD", b[:2500])
    kl = []
    for l in open(d, encoding="utf-8"):
        if l.startswith("KL|"):
            kl.append(l.strip().split("|")[1:])
        elif l[:2] not in ("M|", "P|", "B|", "F|", "E|", "I|"):
            print(l.rstrip()[:700])
    t1 = time.time()
    r = subprocess.run(["node", os.path.join(TU, "maluj.js"), d, out, str(roz[0]), str(roz[1])], capture_output=True, text=True, encoding="utf-8")
    if r.stderr:
        print(r.stderr[:1500])
    wiersze, ost, film = [], None, None
    if op["--film"]:
        w_, h_ = roz[0] // 2 * 2, roz[1] // 2 * 2
        film = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % roz, "-r", "30", "-i", "-", "-vf", "crop=%d:%d:0:0" % (w_, h_), "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", op["--film"]], stdin=subprocess.PIPE)
    for nr, id_, t, nap, barwa, kino, cc in kl:
        f = os.path.join(out, "k%04d.ppm" % (int(nr) * 100))
        if not os.path.exists(f):
            continue
        im = przygas(Image.open(f).convert("RGB"), cc)
        d_, (W, H) = ImageDraw.Draw(im), roz
        for y0, y1 in ((0, 0.115 * float(kino)), (1 - 0.115 * float(kino), 1)):
            if y1 - y0 > 0.001:
                d_.rectangle((0, y0 * H, W, y1 * H), fill="black")
        nap, _, szept = nap.partition("^")
        if szept:
            d_.text((W / 2, H * 0.94), szept, font=ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Bold.ttf"), max(7, int(H * 0.062))), fill="white", stroke_width=max(1, H // 130), stroke_fill="#1b1230", anchor="mm")
        if nap:
            for w, y, r in zip(nap.split("~"), (0.115, 0.23, 0.32), (0.12, 0.055, 0.055)):  # miejsca jak na telefonie 667 x 375
                c = ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Bold.ttf"), max(7, int(H * r)))
                d_.text((W / 2, H * y), w, font=c, fill=barwa, stroke_width=max(1, H // 130), stroke_fill="#1b1230", anchor="mm")
        if op["--podpis"] == "1":
            d_.text((4, H - 13), "%s %s" % (id_, t), fill="white", stroke_width=1, stroke_fill="black")
        if film:
            film.stdin.write(im.tobytes())
            continue
        if ost is None or op["--koniec"] == "0" and (id_ != kto_ or float(t) < ost) or (int(op["--kol"]) and len(wiersze[-1]) >= int(op["--kol"])):
            wiersze.append([])
        ost, kto_ = float(t), id_
        wiersze[-1].append(im)
    if film:
        film.stdin.close()
        film.wait()
        print("film", op["--film"], os.path.getsize(op["--film"]) // 1024, "KB")
    if wiersze:
        n = max(map(len, wiersze))
        A = Image.new("RGB", (n * roz[0], len(wiersze) * roz[1]))
        for j, w in enumerate(wiersze):
            for i, im in enumerate(w):
                A.paste(im, (i * roz[0], j * roz[1]))
        A.save(plik, quality=86)
        print("plansza", A.size)
    for f in os.listdir(out):
        os.remove(os.path.join(out, f))
    os.rmdir(out)
    print("luau %.1f s, rysowanie %.1f s" % (t1 - t0, time.time() - t1))


PO_GOLU = '''
local Atak, Dane, T, L = require({ _mod = "init" }), require({ _mod = "BoiskoDane" }), require({ _mod = "Tempo" }), require({ _mod = "Klocki" })
workspace.CurrentCamera.FieldOfView, workspace.CurrentCamera.ViewportSize = 43, { X = 1280, Y = 592 }
local BI = (Dane.CF * Dane.BRAMKA):Inverse()
local a = Atak.nowy(nowy("Folder"))
a:naBoisku({ G = Dane.CF * Vector3.new(%s, 0, %s) })
local kon = T.scena(T.SPOKOJ) -- wtedy gra przechodzi do kapsuły
local kam
for t = 0, kon, 1 / 30 do
	kam = a:ujecie(t)
	a:ustaw(t, kam)
end
kam = a:ujecie(kon)
a:ustaw(kon, kam)
local function v(p) return ("%%.2f, %%.2f, %%.2f"):format(p.X, p.Y, p.Z) end
local b = L.pozy(a.bramkarz).kosci.LowerTorso
local p, k = BI * a.poz, BI * b.Position
print(("{ Vector3.new(%%s), Vector3.new(%%.2f, 0, %%.2f), Vector3.new(%%s) }, -- %s, piłka %%s"):format(v(p), k.X, k.Z, v(BI * kam.Position), if p.Magnitude > 16 or p.Z < -3.4 then "POZA ZASIĘGIEM: kapsuła weźmie ją z siatki" else "w zasięgu"))
'''


def po_golu(a):
    out, obrona, atak = a[0], a[1], a[2] if len(a) > 2 else "klebek"
    x, z = (a[3] if len(a) > 3 else "0,4").split(",")
    os.makedirs(out, exist_ok=True)
    s = P.sklej(atak, obrona, "Gol", 'MOD["BoiskoDane"] = function(script)\n%s\nend\n' % open(os.path.join(ZR, "wspolne", "BoiskoDane.luau"), encoding="utf-8").read())
    p, d = os.path.join(out, "_golu.luau"), os.path.join(out, "_golu.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(s + "\n" + PO_GOLU % (x, z, obrona + ", strzał " + atak))
    b = P.luau(p, d)
    print(open(d, encoding="utf-8").read()[-1500:], "BLAD " + b[:1500] if b else "")


def test(a):
    out = a[0]
    os.makedirs(out, exist_ok=True)
    kod = open(os.path.join(TU, "test_kapsuly.luau"), encoding="utf-8").read()
    przed, kod = kod.split("--#MODULY#--")
    p, d = os.path.join(out, "_test.luau"), os.path.join(out, "_test.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(sklej('local CO, STREFA = "%s", "%s"\n%s' % (a[1] if len(a) > 1 else "", a[2] if len(a) > 2 else "", kod), przed))
    b = P.luau(p, d, 900)  # część to najwyżej minuta pracy, ale obok gry i innych agentów potrafi trwać kilka razy dłużej
    o = open(d, encoding="utf-8").read()
    print(o[-6000:])
    if b:
        print("BLAD", b[:2500])
    sys.exit(0 if not b and "WSZYSTKO DOBRZE" in o else 1)  # niespełniony warunek testu to też błąd, nie tylko awaria


if __name__ == "__main__":
    a = sys.argv[1:]
    test(a[1:]) if a and a[0] == "--test" else po_golu(a[1:]) if len(a) > 2 and a[0] == "--po-golu" else scena(a) if len(a) > 2 else print(__doc__)
