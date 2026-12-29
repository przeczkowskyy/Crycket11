"""Podgląd skilla NA BOISKU poza Studio: boisko, gracz w dowolnym miejscu, wąskie plansze i kamera gry. Bez poświaty i świateł.
python -B narzedzia/podglad/podglad_gry.py <atak> <obrona> <Gol|Obrona> <folder poza repo> <x,z gracza> czasy... [--roz SZERxWYS] [--kol n] [--nastroj noc|papier|szary] [--strefa trawa|pustynia|candy|ocean|wulkan|kosmos]
Wypisuje też, ile trójkątów i ruchomych części ma w tej chwili skill z obroną (SKILL …, a w nawiasie grupa trójkąty/ruchome).
x,z: miejsce gracza w układzie boiska (0,-33 to bramka, 0,34 to przeciwny koniec)."""
import os, re, subprocess, sys, time
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import podglad as P
WSP = os.path.join(os.path.dirname(P.P), "wspolne")
KOD = '''
local Atak = require({ _mod = "init" })
local Boisko, Dane = require({ _mod = "Boisko" }), require({ _mod = "BoiskoDane" })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = %(szer)d, Y = %(wys)d }
local swiat, tlo = nowy("Folder"), nowy("Folder")
require({ _mod = "Swiat" }).kotwicz(require({ _mod = "Katalog" }).wg.STREFY["%(strefa)s"].nr) -- tak jak gra przed strzałem: pas gracza staje w miejscu pojedynku
local b = Boisko.nowe(tlo, "%(strefa)s")
do -- w grze niebo jedzie za graczem (Swiat.ustaw), tu trzeba je postawić nad tym pasem
	local nr = require({ _mod = "Katalog" }).wg.STREFY["%(strefa)s"].nr
	require({ _mod = "Swiat" }).niebo(require({ _mod = "LobbyDane" }).Z[nr])
end
b:oddaj(true)
local G = Dane.CF * Vector3.new(%(x)s, 0, %(z)s)
if Boisko.szykuj then Boisko.szykuj("%(nastroj)s") end
b:nastroj("%(nastroj)s", G, (Dane.CF * Dane.BRAMKA).Position)
local a = Atak.nowy(swiat)
a:naBoisku({ G = G })
-- trójkąty i części, które ruszyły się od poprzedniej klatki, osobno dla strzału, obrony i reszty (KONTRAKT.md: limit strzał + obrona + smugi)
local function liczby(t, bylo)
	local w = {}
	for _, g in a.dom:GetChildren() do
		local n = if g:IsA("Folder") or g.Name == "Kotwica" then g.Name else "wspolne"
		local x = w[n] or { 0, 0 }
		w[n] = x
		local lista = g:GetDescendants()
		table.insert(lista, g)
		for _, d in lista do
			if d:IsA("BasePart") and d.Transparency < 0.985 and d.CFrame.Position.Y > -200 then
				local e = rawget(d, "_em")
				if not e then x[1] += 12 else
					for _, f in e.em.t do
						local p, q, r = e.em.w[f[1]], e.em.w[f[2]], e.em.w[f[3]]
						if (q - p):Cross(r - p).Magnitude > 1e-9 then x[1] += 1 end
					end
				end
				local c = bylo[d]
				if not c or (c.Position - d.CFrame.Position).Magnitude > 1e-4 or (c.XVector - d.CFrame.XVector).Magnitude > 1e-4 then x[2] += 1 end
			end
		end
	end
	local s, o = { 0, 0 }, {}
	for _, n in { "strzal", "obrona", "Kotwica" } do for i = 1, 2 do s[i] += (w[n] or { 0, 0 })[i] end end
	for n, x in w do table.insert(o, ("%%s %%d/%%d"):format(n, x[1], x[2])) end
	table.sort(o)
	print(("SKILL %%.2f s: trojkatow %%d, ruchomych %%d   (%%s)"):format(t, s[1], s[2], table.concat(o, ", ")))
end
print(("ZBUDOWANE, siatek %%d, trojkatow %%d"):format(LICZ.siatki, LICZ.trojkaty))
for _, t in { %(czasy)s } do
	b:fala(300 * math.clamp((t - 0.05) / 1.1, 0, 1) ^ 2, 300 * math.clamp((t - require({ _mod = "Tempo" }).DZIEN) / 1.2, 0, 1) ^ 2)
	b:ustaw(t, 0)
	local kam = a:ujecie(t)
	a:ustaw(t - 1 / 60, kam)
	local bylo = {}
	for _, d in swiat:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 0.985 then bylo[d] = d.CFrame end end
	a:ustaw(t, kam)
	liczby(t, bylo)
	zrzut({ tlo, swiat }, t, kam, 43)
end
'''


def main():
    a = sys.argv[1:]
    op = {"--roz": "960x444", "--kol": "2", "--nastroj": "noc", "--strefa": "trawa"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    roz, kol = tuple(map(int, op["--roz"].split("x"))), int(op["--kol"])
    atak, obrona, kon, out, xz, czasy = a[0], a[1], a[2], a[3], a[4].split(","), a[5:]
    os.makedirs(out, exist_ok=True)
    s = P.sklej(atak, obrona, kon, "")
    atlasy = sorted(f[:-5] for f in os.listdir(WSP) if f.startswith("MieszankaAtlas"))
    for n in ("BoiskoDane", "Katalog", "Liczby", "LobbyDane", "Nieba", "Swiat", "Mieszanka", *atlasy, "Strefy/Bryly", "Strefy/Czesci", "Strefy/" + op["--strefa"], "Kibice", "Boisko"):
        m = open(os.path.join(WSP, n + ".luau"), encoding="utf-8").read()
        m = "\n".join(l for l in m.split("\n") if not l.startswith(("local Wspolne =", "local Strefy =")))
        m = re.sub(r'script\.Parent(?:\.Parent)?:WaitForChild\(("\w+")\)', r"{ _mod = \1 }", m)
        m = re.sub(r'(?:Wspolne|Strefy):(?:WaitForChild|FindFirstChild)\(("?\w+"?|if [^()]+)(?:, \d+)?\)', r"{ _mod = \1 }", m)
        m = m.replace("script.Parent.Parent.", "script.Parent.")  # tu wszystkie moduły leżą obok siebie
        n = n.split("/")[-1]
        assert 'MOD["%s"]' % n not in s, "dwa moduły o nazwie " + n
        s += '\nMOD["%s"] = function(script)\n%s\nend' % (n, m)
    s += KOD % dict(szer=roz[0], wys=roz[1], x=xz[0], z=xz[1], czasy=", ".join(czasy), nastroj=op["--nastroj"], strefa=op["--strefa"])
    p, d = os.path.join(out, "_g.luau"), os.path.join(out, "_g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    t0 = time.time()
    b = P.luau(p, d)
    if b:
        print("BLAD", b[:2500])
    t1 = time.time()
    print(subprocess.run(["node", os.path.join(P.TU, "maluj.js"), d, out, str(roz[0]), str(roz[1])], capture_output=True, text=True, encoding="utf-8", env=dict(os.environ, NASTROJ=op["--nastroj"])).stdout[-3000:])  # światło otoczenia jak w grze (POPIOL w init.client.luau)
    im = []
    for c in czasy:
        f = os.path.join(out, "k%04d.ppm" % round(float(c) * 100))
        if os.path.exists(f):
            x = Image.open(f).convert("RGB")
            ImageDraw.Draw(x).text((6, 4), c + " s", fill="white")
            os.remove(f)
            im.append(x)
    if im:
        A = Image.new("RGB", (roz[0] * kol, roz[1] * ((len(im) + kol - 1) // kol)))
        for i, x in enumerate(im):
            A.paste(x, (i % kol * roz[0], i // kol * roz[1]))
        A.save(os.path.join(out, "arkusz.jpg"), quality=88)
    print("luau %.1f s, rysowanie %.1f s" % (t1 - t0, time.time() - t1))


if __name__ == "__main__":
    main()
