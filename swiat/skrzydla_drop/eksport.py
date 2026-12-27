# -*- coding: utf-8 -*-
"""Wyjmuje z prawdziwego kodu gry to, z czego Blender składa scenę zdobywania BUTTERFLY EFFECT: ruch kotka z zeszytem (klatka po klatce) i siatki rzeźb olbrzyma oraz motylków.
PYTHONUTF8=1 python -B swiat/skrzydla_drop/eksport.py      → robocze/motyl/drop/gra.pkl (ok. minuty; Studio niepotrzebne)"""
import importlib.util, os, pickle, re, sys, time
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "swiat", "film_promo"), os.path.join(KOR, "narzedzia", "podglad")]
import czasy as C  # noqa: E402
import zapiecz as Z  # noqa: E402
_s = importlib.util.spec_from_file_location("eksport_promo", os.path.join(KOR, "swiat", "film_promo", "eksport.py"))  # sposób z filmu promocyjnego: zrzut sceny i czytanie go
EP = importlib.util.module_from_spec(_s); _s.loader.exec_module(EP)
DOM = os.path.join(KOR, "robocze", "motyl", "drop")
NAJ = os.path.join(KOR, "zrodla", "klient", "NotatnikNajlepsze")
czytaj = lambda *s: open(os.path.join(*s), encoding="utf-8").read()

SCENA = '''
local function RSW(n) return require(wezel("RS/Crycket/" .. n)) end
local Postac, Katalog, Wzory = RSW("Postac"), RSW("Katalog"), RSW("Wzory")
local Notatnik, Rzeczy = require(wezel("RS/Notatnik")), require(wezel("RS/Rzeczy"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local cam = workspace.CurrentCamera
cam.ViewportSize, cam.FieldOfView, cam.CFrame = { X = 1280, Y = 720 }, 50, CF(0, 9, 40)
local swiat = nowy("Folder")
swiat.Name, swiat.Parent = "tlo", workspace
local CK = CF(0, 0, 0)
f_uklad(CK)
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, swiat, true)
local m = Rzeczy.notatnik("notes5", swiat)
local W = { skill = "skrzydla", rzadkosc = Katalog.wg.SKILLE.skrzydla.rzadkosc, szansa = Wzory.szansaSkilla("skrzydla"), nowy = true }
local n, wyslane, PRZES = nil, false, 0
local function krok(t, dt)
	if t < 0 then
		cam.CFrame, cam.FieldOfView = CK * CF(0, 4.2, 0) * KAT(0, math.rad(150), 0) * KAT(math.rad(-22), 0, 0) * CF(0, 0, 25), 55
		kot:ustaw(CK, { t = t + 20, dt = dt, bieg = 0, faza = 0, niesie = 1, ped = V3(0, 0, 0) })
		m:niesiony(kot.R)
		return
	end
	if not n then
		Notatnik.przygotuj("notes5")
		n = Notatnik.graj({ m = m })
		PRZES = -n.e
	end
	local s = n:ustaw(t + 20, dt, CK)
	s.t, s.dt = t + 20, dt
	kot:ustaw(CK, s)
	n:rysuj(kot.R)
	cam.CFrame, cam.FieldOfView = n:kamera()
	if t >= 0.35 and not wyslane then
		wyslane = true
		n:wynik(W)
	end
end
local t = -0.7
while not (n and n.os) do t += 1 / 60 krok(t, 1 / 60) end
local A = n.os.AKT + PRZES
print("AKT", A, "WYBUCH", n.os.WYBUCH + PRZES, "nr", n.os.nr)
while t + 1 / 60 < A + %(od).5f - 1 / 60 do t += 1 / 60 krok(t, 1 / 60) end
local POMIN = { Kostka = true, Noc = true, Latarnia = true }
for i = 0, %(ile)d do
	local cel = A + %(od).5f + i / %(fps)d
	local dt = (cel - t) / 2
	krok(t + dt, dt)
	krok(cel, dt)
	t = cel
	for _, d in n.ef.dom._dz do if string.sub(d._p.Name, 1, 5) == "najS_" then POMIN[d._p.Name] = true end end
	f_klatka(i, { swiat, n.ef.dom }, POMIN)
	local H = kot.R.Head
	f_kotwica("hp", H.Position) f_kotwica("hx", H.XVector) f_kotwica("hy", H.YVector) f_kotwica("hz", H.ZVector)
	local c = cam.CFrame
	f_kotwica("gk", c.Position) f_kotwica("gc", c * V3(0, 0, -10)) f_kotwica("gf", V3(cam.FieldOfView, 0, 0))
	f_kotwica("ksiazka", n.gdzie)
	if n.ef.godW then f_kotwica("godlo", n.ef.godW) end
end
local wz = nowy("Folder")
wz.Name = "wzory"
for _, w in require(wezel("RS/NotatnikNajlepsze/NajSkrzydla")).wzory do
	local x = n.ef[w[1]]
	local p = if type(x) == "table" and x[1] and w[3] ~= 0 then x[1] else x
	p.Name, p.CFrame, p.Parent = w[1], CF(0, 0, 0), wz
end
f_klatka(5000, { wz })
'''


def main():
    os.makedirs(DOM, exist_ok=True)
    K, P = EP.K, EP.P
    # moduł z kluczami z czasy.py zamiast wypieczonych, a w spisie scen dopisany wpis (dopóki go tam nie ma)
    m = czytaj(NAJ, "NajSkrzydla.luau")
    dane = Z.blok(False)
    m = re.sub(r"-- <DANE>.*?-- </DANE>", lambda _: dane, m, flags=re.S)
    m = m.replace("rysuj = function(", "zostaw = true, rysuj = EKSPORT or function(")  # rzeczy z Blendera nie są tu potrzebne
    m = m.replace("\nreturn {\n", "\nlocal EKSPORT = function(_, s, q) zeszyt(s, q) end\nreturn {\n")
    ini = czytaj(NAJ, "init.luau")
    if "NajSkrzydla" not in ini:
        ini = ini.replace('smok = "NajSmok",', 'smok = "NajSmok", skrzydla = "NajSkrzydla",')
    for n, x in (("_naj.luau", m), ("_init.luau", ini)):
        open(os.path.join(DOM, n), "w", encoding="utf-8", newline="\n").write(x)
    ZR, kl = K.ZR, os.path.join(K.ZR, "klient")
    pusty = os.path.join(EP.TU, "sceny", "pusty.luau.txt")
    pod = {"RS/" + n: os.path.join(kl, n + ".luau") for n in ("Ruletka", "Obroncy", "Notatnik", "NotatnikEfekty", "Rzeczy")}
    pod["RS/KotObroncy"] = os.path.join(ZR, "pojedynek", "Ataki", "zwykly", "DaneKota.luau")
    pod["RS/DaneKota"] = os.path.join(ZR, "pojedynek", "Ataki", "zwykly", "DaneKota.luau")
    pod["RS/NotatnikOtwarcia"], pod["RS/NotatnikNajlepsze"] = os.path.join(kl, "NotatnikOtwarcia", "init.luau"), os.path.join(DOM, "_init.luau")
    pod.update({"RS/NotatnikOtwarcia/Otwarcie%d" % i: os.path.join(kl, "NotatnikOtwarcia", "Otwarcie%d.luau" % i) if i == 5 else pusty for i in range(1, 12)})
    pod.update({"RS/NotatnikNajlepsze/" + n: os.path.join(DOM, "_naj.luau") if n == "NajSkrzydla" else pusty for n in re.findall(r'"(Naj\w+)"', ini)})
    md = os.path.join(ZR, "wspolne", "Modele")
    pod.update({"RS/Crycket/Modele": os.path.join(md, "init.luau"), "RS/Crycket/Modele/Notatniki/notes5": os.path.join(md, "Notatniki", "notes5.luau")})
    at = os.path.join(ZR, "pojedynek", "Ataki", "skrzydla")
    pod.update({"RS/Pojedynek/Ataki/skrzydla/%s" % f[:-5]: os.path.join(at, f) for f in ("DaneSkrzydel.luau", "DaneRoju.luau")})
    ile = round((C.KONIEC_FILMU - C.POCZATEK_FILMU) * C.FPS)
    kod = EP.ZRZUT + SCENA % {"od": C.POCZATEK_FILMU, "ile": ile, "fps": C.FPS}
    p, t = os.path.join(DOM, "_gra.luau"), os.path.join(DOM, "_gra.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, podmien=pod))
    t0 = time.time()
    b = P.luau(p, t, 280)
    if b:
        print("BLAD", b[:2500])
    d = EP.parsuj(t)
    d["n"] = ile + 1
    pickle.dump(d, open(os.path.join(DOM, "gra.pkl"), "wb"))
    print("%.1f s, siatek %d, części %d, klatek %d" % (time.time() - t0, len(d["siatki"]), len(d["czesci"]), d["n"]))
    for nr, (nazwa, grupa) in d["czesci"].items():
        if grupa == "wzory":
            e = d["ruch"][nr][-1]
            s = d["siatki"].get(e[1])
            print("  ", nazwa, "trójkątów", len(s["t"]) if s else "?", "rozmiar", e[2].round(2), "neon" if e[5] else "", "obrazek" if e[6] else "")
    if not b:
        for x in (p, t, os.path.join(DOM, "_naj.luau"), os.path.join(DOM, "_init.luau")):
            os.remove(x)


if __name__ == "__main__":
    main()
