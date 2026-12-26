#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Rysuje ruletkę klatka po klatce poza Studio: prawdziwy kotek (Postac.luau), ruch i kostki (Ruletka.luau), obrońca (Obroncy.luau) i boisko.
python -B narzedzia/obroncy_test/podglad_ruletki.py <plansza.jpg poza repo> [--widok gra|bok|gora] [--co 0.06] [--do 0.72] [--szyb 25] [--strona 1] [--strefa trawa] [--roz 420x300] [--kol 4] [--obronca 1]
  gra: kamera gracza; bok: z bliska, nieruchoma względem kotka. Potrzebny node i program luau (narzedzia/bin)."""
import os, subprocess, sys, tempfile
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(TU), "podglad"))
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
KOD = '''
local function RSW(n) return require(wezel("RS/Crycket/" .. n)) end
local BD, Katalog, Swiat, Postac, Rul, Obr = RSW("BoiskoDane"), RSW("Katalog"), RSW("Swiat"), RSW("Postac"), require(wezel("RS/Ruletka")), require(wezel("RS/Obroncy"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, exp, pi, min = math.sin, math.cos, math.exp, math.pi, math.min
local tlo, kt = nowy("Folder"), nowy("Folder")
Swiat.kotwicz(Katalog.wg.STREFY["%(strefa)s"].nr)
workspace.CurrentCamera.CFrame = CF(0, 10, 30)
local b = RSW("Boisko").nowe(tlo, "%(strefa)s")
local C = BD.CF
local kot = Postac.nowa(require(wezel("RS/DaneKota")), kt, true)
local rul, kurz = Rul.nowa(Katalog.RULETKA), Rul.kurz(kt)
local wrog = %(obronca)s == 1 and Postac.nowa(Obr.dane(require(wezel("RS/DaneKota")), "%(strefa)s"), kt, nil) or nil
local DT, SZ, RP = 1 / 60, %(szyb)s, BD.RP
local p, v, kat, w, pp, obr, faza = V3(-4, 0, 8), V3(0, 0, -1) * SZ, 0, 0, V3(-4, RP, 6), CF(), 0
local OD = 0.1
local n, nast = 0, 0
for i = 0, math.floor((%(do_)s + OD) / DT) do
	local t = i * DT
	local e = t - OD
	if e >= 0 and not n0 then
		n0 = true
		local od = pp - p
		rul:start(0, -1, %(strona)s, (math.atan2(-od.X, -od.Z) - kat + pi) %% (2 * pi) - pi, V3(od.X, 0, od.Z).Magnitude, pp.Y)
		kurz:rusza(t, p)
	end
	rul:krok(DT)
	local bieg = min(1, SZ / 17)
	local cel = V3(0, 0, -1) * SZ * (if rul.trwa then Katalog.RULETKA.szybkosc else 1)
	v += (cel - v) * (1 - exp(-DT * 14))
	p += v * DT
	faza += SZ / (5.6 * math.max(1, SZ / 24)) * 2 * pi * DT
	local stara = pp
	if rul.trwa then
		local a, d, y = rul:pilka()
		a += kat + rul.obrot
		pp = p + V3(-sin(a) * d, y, -cos(a) * d)
		kurz:smuga(t, pp)
	else
		pp += (p + V3(0.42 * cos(faza) * 0.65, RP, -2.0 - 0.95 * sin(pi * ((faza / pi) %% 1) ^ 0.8)) - pp) * (1 - exp(-DT * 24))
	end
	local dp = (pp - stara) * V3(1, 0, 1)
	obr = CFrame.fromAxisAngle(Vector3.yAxis:Cross(dp).Unit, dp.Magnitude / RP) * obr
	b:ustawPilke(pp, obr)
	if e > 0.3 and e < 0.317 then kurz:unik(t, p) end
	w += ((if rul.trwa and rul.t < rul.L.trwa - 0.08 then 1 else 0) - w) * (1 - exp(-DT * 22))
	local cf = C * CF(p) * KAT(0, kat + rul.obrot, 0)
	kot:ustaw(cf, { t = t, dt = DT, bieg = bieg * (1 - w), faza = faza, skret = 0, ped = C:VectorToWorldSpace(v), wzrok = -0.9 * sin(rul.obrot),
		ruletka = if w > 0.01 then { w = w, p = C * pp, r = RP, lapa = if %(strona)s > 0 then "Right" else "Left", strona = %(strona)s } else nil })
	kurz:ustaw(t, C)
	if wrog then wrog:ustaw(C * CF(-4 + 9 - 34 * (e - 0.05), 0.55 * 0.77, -2) * KAT(0, pi / 2, 0) * KAT(1.10, 0, 0), { t = t, dt = DT, kop = 1 }) end
	if e >= nast - 1e-6 then
		nast += %(co)s
		b:ustaw(t, 0)
		local kam
		if "%(widok)s" == "gra" then kam = CFrame.lookAt(C * (p + V3(0, 12, 24)), C * (p + V3(0, 4.2, 0)))
		elseif "%(widok)s" == "gora" then kam = CFrame.lookAt(C * (p + V3(0.1, 17, 5)), C * (p + V3(0, 1, 0)))
		else kam = CFrame.lookAt(C * (p + V3(-9, 4.6, 0)), C * (p + V3(0, 2.4, 0))) end
		zrzut({ tlo, kt }, e, kam, 50)
	end
end
'''


def main():
    a = sys.argv[1:]
    op = {"--widok": "bok", "--co": "0.06", "--do": "0.72", "--szyb": "25", "--strona": "1", "--strefa": "trawa", "--roz": "420x300", "--kol": "4", "--obronca": "1"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    wy, roz, kol = os.path.abspath(a[0]), tuple(map(int, op["--roz"].split("x"))), int(op["--kol"])
    kod = "local n0 = false\n" + KOD % dict(strefa=op["--strefa"], szyb=op["--szyb"], do_=op["--do"], strona=op["--strona"], co=op["--co"], widok=op["--widok"], obronca=op["--obronca"])
    with tempfile.TemporaryDirectory(prefix="c11_ruletka_") as tmp:
        p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write(K.sklej(kod, podmien={"RS/" + n: os.path.join(K.ZR, "klient", n + ".luau") for n in ("Ruletka", "Obroncy")}))
        b = P.luau(p, d)
        if b:
            sys.exit("BLAD " + b[:2500])
        r = subprocess.run(["node", os.path.join(P.TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1])], capture_output=True, text=True, encoding="utf-8")
        if r.returncode:
            sys.exit(r.stderr[:1500])
        im = []
        for f in sorted(x for x in os.listdir(tmp) if x.endswith(".ppm")):
            with Image.open(os.path.join(tmp, f)) as x:
                x = x.convert("RGB")
            ImageDraw.Draw(x).text((6, 4), "%.2f s" % (int(f[1:5]) / 100), fill="white")
            im.append(x)
    A = Image.new("RGB", (roz[0] * kol, roz[1] * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        A.paste(x, (i % kol * roz[0], i // kol * roz[1]))
    A.save(wy, quality=90)
    print("→", wy, "klatek", len(im))

if __name__ == "__main__":
    main()
