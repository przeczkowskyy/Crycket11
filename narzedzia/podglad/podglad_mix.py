# -*- coding: utf-8 -*-
"""Podgląd samych kształtów z Mix.luau (rój, wstęga, pierścień, dym, płomień, wybuch, rzeźba, napis) bez boiska i bez całego skilla.
python -B narzedzia/podglad/podglad_mix.py <wynik.jpg> [scena.luau] [czasy…] [--roz 960x444] [--kol 2] [--para klebek tytan]
Bez sceny rysuje katalog wszystkich kształtów: narzedzia/podglad/mix_scena.luau (dobry wzór własnej próby). Scena to
    local Mix, L, S, dom, modul = …      -- modul("Nazwa") wczytuje dowolny moduł złożonej pary, na przykład modul("SiatkiStrzalu")
    …budowa…
    return function(t) …jedna klatka… end, kamera (CFrame, opcjonalnie)
Wypisuje trójkąty i widoczne części. Jedną gotową rzeźbę pokaże podglad_modeli.py dane:<plik>."""
import os, subprocess, sys, tempfile
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import podglad as P
sys.stdout.reconfigure(encoding="utf-8")
KOD = '''
MOD["_scena"] = function(...)
%(scena)s
end
workspace.CurrentCamera.ViewportSize = { X = %(szer)d, Y = %(wys)d }
local function modul(n) return require({ _mod = n }) end
local dom, tlo = nowy("Folder"), nowy("Folder")
local L = modul("Klocki")
local ust, kam = MOD["_scena"](modul("Mix"), L, modul("Siatki"), dom, modul)
kam = kam or CFrame.lookAt(Vector3.new(0, 7, 24), Vector3.new(0, 3.4, 0))
local pod = nowy("Part")
pod.Size, pod.CFrame, pod.Color, pod.Parent = Vector3.new(400, 0.1, 400), CFrame.new(0, -0.05, 0), Color3.fromRGB(44, 104, 96), tlo
for _, t in { %(czasy)s } do
	L.kamera(kam.Position)
	L.zbieraj()
	ust(t)
	L.oddaj()
	local tr, cz = 0, 0
	for _, d in dom:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.985 then
			cz += 1
			local e = rawget(d, "_em")
			tr += if e then #e.em.t else 12
		end
	end
	print(("t %%.2f: trojkatow %%d, czesci %%d"):format(t, tr, cz))
	zrzut({ tlo, dom }, t, kam, 43)
end
'''


def main():
    a = sys.argv[1:]
    op = {"--roz": "960x444", "--kol": "2"}
    para = ["klebek", "tytan"]
    if "--para" in a:
        i = a.index("--para"); para = a[i + 1:i + 3]; del a[i:i + 3]
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    if not a:
        sys.exit(__doc__)
    wy, reszta = os.path.abspath(a[0]), a[1:]
    scena = reszta.pop(0) if reszta and reszta[0].endswith(".luau") else os.path.join(P.TU, "mix_scena.luau")
    czasy = reszta or ["0.4", "1.2"]
    roz, kol = tuple(map(int, op["--roz"].split("x"))), int(op["--kol"])
    tmp = tempfile.mkdtemp(prefix="c11_mix_")
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    kod = KOD % dict(scena=open(scena, encoding="utf-8").read(), szer=roz[0], wys=roz[1], czasy=", ".join(czasy))
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej(para[0], para[1], "Gol", kod))
    b = P.luau(p, d)
    if b:
        print("BLAD (numery wierszy dotyczą %s)" % p, b[:2500])
    r = subprocess.run(["node", os.path.join(P.TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1])], capture_output=True, text=True, encoding="utf-8")
    print("\n".join(x for x in r.stdout.splitlines() if " smugi " not in x)[:3000], r.stderr[:1500])
    im = []
    for c in czasy:
        f = os.path.join(tmp, "k%04d.ppm" % round(float(c) * 100))
        if os.path.exists(f):
            x = Image.open(f).convert("RGB")
            ImageDraw.Draw(x).text((6, 4), c + " s", fill="white")
            im.append(x)
    if im:
        kol = min(kol, len(im))
        A = Image.new("RGB", (roz[0] * kol, roz[1] * ((len(im) + kol - 1) // kol)))
        for i, x in enumerate(im):
            A.paste(x, (i % kol * roz[0], i // kol * roz[1]))
        A.save(wy, quality=92)
        print("→", wy)


if __name__ == "__main__":
    main()
