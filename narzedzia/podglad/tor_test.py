# -*- coding: utf-8 -*-
"""Czy piłka i kamera lecą płynnie z każdego miejsca boiska: od kopnięcia do obrony, klatka po klatce (60 na sekundę), bez rysowania efektów.
python -B narzedzia/podglad/tor_test.py [--strzal lod,smok] [--obrona dzwon,fala] [--miejsca "0,62;-40,50"]
Błąd to skok piłki albo kamery w jednej klatce, dużo większy niż w klatkach obok. Zamierzone: teleport przez lustro (`lustro`) i ukryte w chmurze cięcie w `sen`,
gdzie piłka i kamera przenoszą się razem (wtedy liczy się tylko piłka widziana z kamery)."""
import concurrent.futures as cf, os, re, shutil, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import podglad as P
sys.stdout.reconfigure(encoding="utf-8")
MIEJSCA = "0,28;16,4;-7,13;0,62;-40,50;38,58;24,-10"
TELEPORT, CIECIE = {"lustro"}, {"sen"}
KOD = '''
local Atak = require({ _mod = "init" })
local U = require({ _mod = "Uklad" })
local Czas = require({ _mod = "Czas" })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = 667, Y = 375 }
local a = Atak.nowy(nowy("Folder"))
a._czesc = function() return nil end -- bez efektów: liczy się tylko tor
for _, m in { %s } do
	a:naBoisku({ G = U.BRAMA * Vector3.new(m[1], 0, m[2] + 33) })
	local pp, rp, sp, sr = nil, nil, nil, nil
	local naj, kiedy, najr, kiedyr = 0, 0, 0, 0
	for i = 0, math.ceil((Czas.KON + 0.1 - Czas.U1 + 0.05) * 60) do
		local t = Czas.U1 - 0.05 + i / 60
		local kam = a:ujecie(t)
		a:ustaw(t, kam)
		local p, r = a.poz, kam:PointToObjectSpace(a.poz) -- piłka na boisku i piłka widziana z kamery
		if pp then
			local v, w = p - pp, r - rp
			if sp then -- skok: zmiana prędkości między klatkami, w studach na klatkę
				local s, u = (v - sp).Magnitude, (w - sr).Magnitude
				if s > naj then naj, kiedy = s, t end
				if u > najr then najr, kiedyr = u, t end
			end
			sp, sr = v, w
		end
		pp, rp = p, r
	end
	print(("TOR %%g,%%g %%.2f %%.2f %%.2f %%.2f"):format(m[1], m[2], naj, kiedy, najr, kiedyr))
end
'''


def jeden(q):
    at, ob, mi, tmp = q
    kod = KOD % ", ".join("{ %s }" % m for m in mi)
    p = os.path.join(tmp, "%s_%s.luau" % (at, ob))
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej(at, ob, "Gol", "") + kod)
    b = P.luau(p, p[:-5] + ".txt")
    w = re.findall(r"^TOR (\S+) (\S+) (\S+) (\S+) (\S+)$", open(p[:-5] + ".txt", encoding="utf-8", errors="replace").read(), re.M)
    return at, ob, b, [(m, *map(float, x)) for m, *x in w]


def main():
    a = sys.argv[1:]
    op = {"--strzal": ",".join(sorted(os.listdir(os.path.join(P.P, "Ataki")))), "--obrona": "fala,dzwon", "--miejsca": MIEJSCA}
    for k in op:
        if k in a:
            op[k] = a[a.index(k) + 1]
    mi = [m for m in op["--miejsca"].split(";")]
    tmp, zle = tempfile.mkdtemp(prefix="c11_tor_"), 0
    pary = [(x, o, mi, tmp) for x in op["--strzal"].split(",") for o in op["--obrona"].split(",")]
    with cf.ThreadPoolExecutor(4) as ex:
        for at, ob, b, w in ex.map(jeden, pary):
            if b or len(w) != len(mi):
                zle += 1
                print("BŁĄD %s + %s: %s" % (at, ob, (b or "za mało wyników: %d" % len(w))[:300]))
            sk = [x for x in w if at not in TELEPORT and ((x[1] > GR and at not in CIECIE) or x[3] > GR)]
            zle += bool(sk)
            naj, nk = max(w, key=lambda x: x[1], default=None), max(w, key=lambda x: x[3], default=None)
            if "--cicho" not in a and naj:
                print("%-9s %-8s na boisku %.2f (%s, %.2f s), z kamery %.2f (%s, %.2f s)" % (at, ob, naj[1], naj[0], naj[2], nk[3], nk[0], nk[4]))
            for x in sk:
                print("BŁĄD skok: %s + %s z miejsca %s: na boisku %.1f studa (%.2f s), z kamery %.1f (%.2f s)" % (at, ob, *x))
    shutil.rmtree(tmp, ignore_errors=True)
    print("tory: %d par po %d miejsc, złych %d | %s" % (len(pary), len(mi), zle, "BŁĘDY" if zle else "WSZYSTKO DOBRZE"))
    sys.exit(1 if zle else 0)


GR = 4.0  # studów na klatkę

if __name__ == "__main__":
    main()
