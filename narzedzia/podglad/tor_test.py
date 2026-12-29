# -*- coding: utf-8 -*-
"""Czy piłka i kamera lecą płynnie z każdego miejsca boiska: od kopnięcia do obrony, klatka po klatce (60 na sekundę), bez rysowania efektów.
python -B narzedzia/podglad/tor_test.py [--strzal lod,smok] [--obrona dzwon,fala] [--miejsca "0,62;-40,50"]
Błąd to skok piłki albo kamery w jednej klatce, dużo większy niż w klatkach obok. Zamierzone: teleport przez lustro (`lustro`) i ukryte w chmurze cięcie w `sen`,
gdzie piłka i kamera przenoszą się razem (wtedy liczy się tylko piłka widziana z kamery), oraz cięcia samej kamery, które strzał podaje w `Strzal.CIECIA` (piłka na boisku musi wtedy lecieć płynnie).
RED THREAD ma jeszcze swoją próbę (z każdym bramkarzem): szalik i nitka przez całą scenę trzymają się z dala od szyi i pyszczków obu braci i bramkarza, a po golu i po obronie barwy wracają, zanim scena się skończy."""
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
local ciecia = require({ _mod = "Strzal" }).CIECIA or {}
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
		local tnie = false
		for _, c in ciecia do if t >= c and t - 2 / 60 < c then tnie = true end end -- prędkość porównuje się z poprzednią, więc cięcie widać w dwóch klatkach
		if pp then
			local v, w = p - pp, r - rp
			if sp then -- skok: zmiana prędkości między klatkami, w studach na klatkę
				local s, u = (v - sp).Magnitude, (w - sr).Magnitude
				if s > naj then naj, kiedy = s, t end
				if u > najr and not tnie then najr, kiedyr = u, t end
			end
			sp, sr = v, w
		end
		pp, rp = p, r
	end
	print(("TOR %%g,%%g %%.2f %%.2f %%.2f %%.2f"):format(m[1], m[2], naj, kiedy, najr, kiedyr))
end
'''

KOD_BRACI = '''
local Atak = require({ _mod = "init" })
local U, T = require({ _mod = "Uklad" }), require({ _mod = "Tempo" })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = 667, Y = 375 }
local a = Atak.nowy(nowy("Folder"))
local s = a.strzal
a:naBoisku({ G = U.BRAMA * Vector3.new(-7, 0, 46) })
local function odl(m, p) -- od punktu do ściany kostki; 0: punkt jest w środku
	local q, z = m.CFrame:PointToObjectSpace(p), m.Size / 2
	return Vector3.new(math.max(0, math.abs(q.X) - z.X), math.max(0, math.abs(q.Y) - z.Y), math.max(0, math.abs(q.Z) - z.Z)).Magnitude
end
local naj, koty = {}, {}
for kto, k in { rudy = a.kot, czarny = s.brat, bramkarz = a.bramkarz } do
	for _, c in k.cz do if c.k == "Head" then koty[kto] = { c.m, Vector3.new(0, 0.80, -0.84) * k.k } end end -- ostatni wpis to prawdziwa głowa: jej środek leży w stawie szyi, a pyszczek z przodu
end
for i = 0, math.floor(14.7 * 40) do
	local t = i / 40
	a:ustaw(t, a:ujecie(t))
	for kto, b in koty do
		if b[1].Transparency == 1 then continue end
		for co, zbior in { nitka = s.nic.cz, kolyska = s.kol.cz, szalik = s.szal.cz } do
			for _, c in zbior do
				if not c.wl then continue end
				for gdzie, p in { szyja = b[1].Position, pysk = b[1].CFrame * b[2] } do
					local n, d = kto .. " " .. gdzie .. " " .. co, odl(c.m, p)
					if not naj[n] or d < naj[n][1] then naj[n] = { d, t } end
				end
			end
		end
	end
end
for n, w in naj do print(("BLISKO %s %.2f %.2f"):format(n, w[1], w[2])) end
print(("BARWY %.2f %.2f"):format(T.DZIEN + 1.3, T.KONIEC_SCENY))
'''


def bracia(q):  # → lista błędów i najmniejsza odległość
    ob, k, tmp = q
    p = os.path.join(tmp, "bracia_%s_%s.luau" % (ob, k))
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej("bracia", ob, k, "") + KOD_BRACI)
    b = P.luau(p, p[:-5] + ".txt")
    w = open(p[:-5] + ".txt", encoding="utf-8", errors="replace").read()
    od = [(kto, gdzie, co, float(d), float(t)) for kto, gdzie, co, d, t in re.findall(r"^BLISKO (\S+) (\S+) (\S+) (\S+) (\S+)$", w, re.M)]
    ba = re.search(r"^BARWY (\S+) (\S+)$", w, re.M)
    if b or not ba or len({x[:3] for x in od}) != 18:  # trzy koty, szyja i pyszczek; szalik, nitka i jej cieńsze skosy
        return ["BŁĄD bracia + %s (%s): %s" % (ob, k, (b or "za mało wyników: %d" % len(od))[:300])], None
    zle = ["BŁĄD bracia + %s (%s): %s za blisko, %s ma do %s %.2f studa (%.2f s)" % (ob, k, co, kto, "szyi" if gdzie == "szyja" else "pyszczka", d, t) for kto, gdzie, co, d, t in od if d < Z_DALA]
    if float(ba[1]) >= float(ba[2]) - 0.2:
        zle.append("BŁĄD bracia + %s (%s): barwy wracają dopiero w %s s, a scena kończy się w %s s" % (ob, k, *ba.groups()))
    return zle, min(x[3] for x in od)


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
        if "bracia" in op["--strzal"].split(","):
            naj, obrony = [], op["--obrona"].split(",") if "--obrona" in a else sorted(os.listdir(os.path.join(P.P, "Obrony")))
            for w, d in ex.map(bracia, [(ob, k, tmp) for ob in obrony for k in ("Gol", "Obrona")]):
                zle += bool(w)
                naj.append(d)
                if w:
                    print("\n".join(w))
            if all(naj):
                print("bracia: %d scen, szalik i nitka najbliżej szyi i pyszczka (bracia i bramkarz) %.2f studa, barwy wracają na czas" % (len(naj), min(naj)))
    shutil.rmtree(tmp, ignore_errors=True)
    print("tory: %d par po %d miejsc, złych %d | %s" % (len(pary), len(mi), zle, "BŁĘDY" if zle else "WSZYSTKO DOBRZE"))
    sys.exit(1 if zle else 0)


GR = 4.0  # studów na klatkę
Z_DALA = 1.0  # studów: bliżej szyi albo pyszczka szalik i nitka nie podchodzą nigdy

if __name__ == "__main__":
    main()
