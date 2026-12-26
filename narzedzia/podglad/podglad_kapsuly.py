"""Podgląd otwierania kapsuły poza Studio (bez poświaty i lamp) oraz testy sceny i zagród. Na boisku strefy stoi jej bramkarz; piłka leży w siatce,
a kamera rusza tam, gdzie kończy ją skill. Na kadrach są czarne pasy i napis losowania (przybliżenie tego, co rysuje Interfejs/Pokaz).
python -B narzedzia/podglad/podglad_kapsuly.py <plansza.jpg poza repo> <strefa> <zwierzak:wariant:wielkość> [...] [--co 0.3] [--od 0] [--do 13] [--bram 1] [--panel 0] [--roz 480x270] [--kol n]
    jeden wiersz planszy na zwierzaka; bram 0: scena bez bramkarza; panel 1: kamera rusza zza kotka na środku boiska, jak z panelu admina
python -B narzedzia/podglad/podglad_kapsuly.py --test <folder poza repo> [sceny|poczatek|kadry|zagrody] [strefa: tylko te kadry]
Potrzebny node i program luau (narzedzia/bin)."""
import os, subprocess, sys, tempfile, time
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
    w["RS/Otwieranie"] = os.path.join(ZR, "klient", "Otwieranie.luau")
    w["RS/DaneKota"] = os.path.join(ZR, "pojedynek", "Ataki", "klebek", "DaneKota.luau")
    for o in ("zwykla", "twierdza", "tytan", "fala", "paszcza", "dziura"):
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
local br = Postac.nowa(require(wezel("RS/DaneBramkarza/" .. ({ "zwykla", "twierdza", "tytan", "fala", "paszcza", "dziura" })[NR])), koty, true)
local BR = BD.CF * BD.BRAMKA
-- koniec skilla: { piłka, bramkarz, kamera, kąt bramkarza }, zmierzone na prawdziwych scenach
local K = ({ { Vector3.new(-4.07, 1.61, 1.44), Vector3.new(-1.19, 0, 1.61), Vector3.new(-12.8, 5.8, 15.7) }, { Vector3.new(0.5, 0.97, -1.7), Vector3.new(3.3, 0, -1.5), Vector3.new(-10.3, 5.67, 20.1) }, { Vector3.new(-0.44, 0.97, -1.3), Vector3.new(3.5, 0, 1.5), Vector3.new(-4.6, 5.66, 23.1) } })[math.min(NR, 3)]
local kotek = BD.CF * CFrame.new(3, 0, 4)
local za = CFrame.lookAt((kotek * CFrame.new(0, 9, 15)).Position, (kotek * CFrame.new(0, 3.5, -6)).Position)
local kam0 = if %(panel)s == 1 then za else BR * CFrame.lookAt(K[3], Vector3.new(0.6, 2.6, 0))
local pilka = %(panel)s ~= 1 and BR * CFrame.new(K[1]) or nil
br:ustaw(BR * CFrame.new(if %(panel)s == 1 then Vector3.new(0, 0, 1.4) else K[2]) * CFrame.Angles(0, math.pi, 0), { t = 1, dt = 0.1, smutek = if %(panel)s == 1 then 0 else 1 })
local nr = 0
for _, w in { %(kto)s } do
	local wyn = { id = w[1], wariant = w[2], rozmiar = w[3], szansa = Wzory.szansa(w[1], w[2], w[3]) }
	local nap, kl_ = "", 0
	local o = Otw.graj({ wynik = wyn, pilka = pilka, bramkarz = if %(bram)s == 1 then { kot = br, od = L.pozy(br), t = 3 } else nil, kamera = kam0, powrot = function() return za, 50 end, napis = function(co, d)
		local szansa = if d and d.szansa then Wzory.napisSzansy(d.szansa):upper() else ""
		if co == "tasma" then nap, kl_ = szansa, d.klasa elseif co == "licznik" then nap = szansa elseif co == "wynik" then nap, kl_ = szansa .. "~" .. string.upper(w[3] .. " " .. w[2] .. " " .. w[1]) .. "~+ PAWS / SEC", Wzory.klasa(w[1], w[2], w[3]) else nap = "" end
	end })
	local kr = {}
	for _, k in o.CH.kroki do table.insert(kr, ("%%.2f:%%s"):format(k.t, k.szansa)) end
	print(("SCENA %%s %%s %%s: klasa %%d, 1 in %%s, ladowanie %%.2f, otwarcie %%.2f, odsloniecie %%.2f, znika %%.2f, koniec %%.2f; kroki %%s"):format(w[1], w[2], w[3], o.klasa, tostring(wyn.szansa), o.CH.ladowanie, o.CH.otwarcie, o.CH.odsloniecie, o.CH.powrot, o.CH.koniec, table.concat(kr, " ")))
	local t, dalej = 0, true
	local kl = %(od)s
	while dalej do
		dalej = not o:ustaw(1 / 60)
		t = o.t
		if (dalej and t >= kl and t <= %(do)s) then
			local cf, fov = o:kamera()
			nr += 1
			print("KL|" .. nr .. "|" .. w[1] .. "|" .. string.format("%%.2f", t) .. "|" .. nap .. "|" .. kl_ .. "|" .. (o:kino() or 0))
			local s = {}
			for _, d in workspace._dz do if d ~= workspace.CurrentCamera then table.insert(s, d) end end
			zrzut({ tlo, koty, unpack(s) }, nr, cf, fov)
			kl += %(co)s
		end
	end
	print("KONIEC zostalo", #workspace:GetDescendants(), #uslugi.Lighting:GetDescendants())
end
'''
BARWY = {"0": "#ffffff", "1": "#d9dee8", "2": "#7be36b", "3": "#5cb8ff", "4": "#c98bff", "5": "#ffd23f"}


def scena(a):
    op = {"--co": "0.3", "--od": "0.02", "--do": "13", "--bram": "1", "--panel": "0", "--roz": "480x270", "--kol": "0"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    plik, strefa, kto = a[0], a[1], [k.split(":") for k in a[2:]]
    roz = tuple(map(int, op["--roz"].split("x")))
    out = tempfile.mkdtemp(dir=os.path.dirname(os.path.abspath(plik)))
    s = sklej(SCENA % {"strefa": strefa, "bram": op["--bram"], "panel": op["--panel"], "od": op["--od"], "do": op["--do"], "co": op["--co"],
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
        elif l[:2] not in ("M|", "P|", "B|", "F|", "E|"):
            print(l.rstrip()[:300])
    t1 = time.time()
    r = subprocess.run(["node", os.path.join(TU, "maluj.js"), d, out, str(roz[0]), str(roz[1])], capture_output=True, text=True, encoding="utf-8")
    if r.stderr:
        print(r.stderr[:1500])
    wiersze, ost = [], None
    for nr, id_, t, nap, klasa, kino in kl:
        f = os.path.join(out, "k%04d.ppm" % (int(nr) * 100))
        if not os.path.exists(f):
            continue
        im = Image.open(f).convert("RGB")
        d_, (W, H) = ImageDraw.Draw(im), roz
        for y0, y1 in ((0, 0.115 * float(kino)), (1 - 0.115 * float(kino), 1)):
            if y1 - y0 > 0.001:
                d_.rectangle((0, y0 * H, W, y1 * H), fill="black")
        if nap:
            for w, y, r in zip(nap.split("~"), (0.115, 0.23, 0.32), (0.12, 0.055, 0.055)):  # miejsca jak na telefonie 667 x 375
                c = ImageFont.truetype(os.path.join(TU, "czcionki", "Silkscreen-Bold.ttf"), max(7, int(H * r)))
                d_.text((W / 2, H * y), w, font=c, fill=BARWY.get(klasa, "white"), stroke_width=max(1, H // 130), stroke_fill="#1b1230", anchor="mm")
        d_.text((4, H - 13), "%s %s" % (id_, t), fill="white", stroke_width=1, stroke_fill="black")
        if ost is None or float(t) < ost or (int(op["--kol"]) and len(wiersze[-1]) >= int(op["--kol"])):
            wiersze.append([])
        ost = float(t)
        wiersze[-1].append(im)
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


def test(a):
    out = a[0]
    os.makedirs(out, exist_ok=True)
    kod = open(os.path.join(TU, "test_kapsuly.luau"), encoding="utf-8").read()
    przed, kod = kod.split("--#MODULY#--")
    p, d = os.path.join(out, "_test.luau"), os.path.join(out, "_test.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(sklej('local CO, STREFA = "%s", "%s"\n%s' % (a[1] if len(a) > 1 else "", a[2] if len(a) > 2 else "", kod), przed))
    b = P.luau(p, d)
    o = open(d, encoding="utf-8").read()
    print(o[-6000:])
    if b:
        print("BLAD", b[:2500])
    sys.exit(0 if not b and "WSZYSTKO DOBRZE" in o else 1)  # niespełniony warunek testu to też błąd, nie tylko awaria


if __name__ == "__main__":
    a = sys.argv[1:]
    test(a[1:]) if a and a[0] == "--test" else scena(a) if len(a) > 2 else print(__doc__)
