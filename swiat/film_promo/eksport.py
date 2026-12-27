# -*- coding: utf-8 -*-
"""Uruchamia prawdziwy kod gry poza Studio i zapisuje sceny filmu dla Blendera: siatki, barwy, obrazki i ruch każdej części.
PYTHONUTF8=1 python -B swiat/film_promo/eksport.py [scena …]     → robocze/film_promo/sceny2/<scena>.pkl  (scena z polem osobno: po jednym pliku na wersję, <scena>@pion.pkl i <scena>@poziom.pkl)"""
import os, pickle, re, sys, time
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "narzedzia", "podglad")]
import podglad as P, podglad_kapsuly as K, podglad_gry as G  # noqa: E402
import kamera, plan  # noqa: E402
WY = os.path.join(KOR, "robocze", "film_promo", "sceny2")
czytaj = lambda *s: open(os.path.join(*s), encoding="utf-8").read()
ZRZUT = czytaj(TU, "zrzut.luau")


def lua_kamery(sc, wer):  # kamera filmu dla rzeczy, które w grze obracają się do widza; false: kamera z gry
    w = []
    for f in range(sc["n"]):
        if isinstance(kamera.ujecie(sc, f).get(wer) or kamera.ujecie(sc, f)["pion"], dict):
            w.append("false")
            continue
        a, b, fov, _ = kamera.kadr(sc, f, wer)
        w.append("{ Vector3.new(%.3f, %.3f, %.3f), Vector3.new(%.3f, %.3f, %.3f), %.2f }" % (*a, *b, fov))
    return "local KAM = { %s }" % ", ".join(w)


def lua_czasy(sc):
    return "local CZASY = { %s }" % ", ".join("%.4f" % kamera.czas(sc["czas"], f) for f in range(sc["n"]))


def skill(sc, wer):
    s = P.sklej(sc["atak"], sc["obrona"], sc.get("wynik", "Gol"), "")
    atlasy = sorted(f[:-5] for f in os.listdir(G.WSP) if f.startswith("MieszankaAtlas"))
    for n in ("BoiskoDane", "Katalog", "Liczby", "LobbyDane", "Nieba", "Swiat", "Mieszanka", *atlasy, "Strefy/Bryly", "Strefy/Czesci", "Strefy/" + sc["strefa"], "Kibice", "Boisko"):
        m = czytaj(G.WSP, n + ".luau")
        m = "\n".join(l for l in m.split("\n") if not l.startswith(("local Wspolne =", "local Strefy =")))
        m = re.sub(r'script\.Parent(?:\.Parent)?:WaitForChild\(("\w+")\)', r"{ _mod = \1 }", m)
        m = re.sub(r'(?:Wspolne|Strefy):(?:WaitForChild|FindFirstChild)\(("?\w+"?|if [^()]+)(?:, \d+)?\)', r"{ _mod = \1 }", m)
        m = m.replace("script.Parent.Parent.", "script.Parent.")
        s += '\nMOD["%s"] = function(script)\n%s\nend' % (n.split("/")[-1], m)
    return s + ZRZUT + lua_kamery(sc, wer) + "\n" + lua_czasy(sc) + '''
local Atak, U = require({ _mod = "init" }), require({ _mod = "Uklad" })
local Boisko, Dane = require({ _mod = "Boisko" }), require({ _mod = "BoiskoDane" })
workspace.CurrentCamera.FieldOfView, workspace.CurrentCamera.ViewportSize = 50, { X = 1080, Y = 1920 }
local swiat, tlo = nowy("Folder"), nowy("Folder")
swiat.Name, tlo.Name = "swiat", "tlo"
local NR = require({ _mod = "Katalog" }).wg.STREFY["%s"].nr
require({ _mod = "Swiat" }).p = Vector3.new(0, 0, require({ _mod = "LobbyDane" }).Z[NR]) -- niebo stoi nad tym pasem
require({ _mod = "Swiat" }).kotwicz(NR)
local b = Boisko.nowe(tlo, "%s")
b:oddaj(true)
local G = Dane.CF * Vector3.new(%s, 0, %s)
b:nastroj("%s", G, (Dane.CF * Dane.BRAMKA).Position)
local a = Atak.nowy(swiat)
a:naBoisku({ G = G })
b:fala(300, 0)
f_uklad(Dane.CF)
for i, t in CZASY do
	b:ustaw(t, 0.8)
	local gra, kam, fov = a:ujecie(t), nil, 43
	if KAM[i] then kam, fov = f_kam(Dane.CF, KAM[i]) else kam = gra end
	workspace.CurrentCamera.FieldOfView = fov
	a:ustaw(t, kam)
	f_klatka(i - 1, { tlo, swiat }, { Starcie = true, Pekniecie = true, Wynik = true })
	local L = Dane.CF:Inverse()
	f_kotwica("pilka", L * a.poz)
	local gl = L * gra
	f_kotwica("gk", gl.Position)
	f_kotwica("gc", gl * Vector3.new(0, 0, -10))
	f_kotwica("gf", Vector3.new(43, math.deg(math.atan2(gl.XVector.Y, gl.YVector.Y)), 0))
	for _, x in a.kot.cz do if x.k == "Head" then f_kotwica("glowa", L * x.m.Position) end end
end
''' % (sc["strefa"], sc["strefa"], *sc["G"], sc.get("nastroj", "noc"))


def wejscie(sc, wer):
    typ = sc["typ"]
    if typ == "skill":
        return skill(sc, wer)
    kod = ZRZUT + "\nlocal function RSW(n) return require(wezel(\"RS/Crycket/\" .. n)) end\nlocal N = %d\n" % sc["n"]
    if "czas" in sc:
        kod += lua_czasy(sc) + "\n"
    szablon = czytaj(TU, "sceny", typ + ".luau.txt")
    for a, b in (("%STREFA%", sc["strefa"]), ("%KTO%", ", ".join('"%s"' % x for x in sc.get("kto", ()))), ("%SZER%", plan.ROZMIAR[wer][0]), ("%WYS%", plan.ROZMIAR[wer][1]), ("%SKOK%", plan.SKOK)):
        szablon = szablon.replace(a, str(b))
    kod += szablon
    ZR = K.ZR
    pod = {"RS/" + n: os.path.join(ZR, "klient", n + ".luau") for n in ("Ruletka", "Obroncy")}
    pod["RS/KotObroncy"] = os.path.join(ZR, "pojedynek", "Ataki", "zwykly", "DaneKota.luau")
    pod["RS/Pojedynek/Ataki/klebek/DaneKota"] = K.moduly()["RS/DaneKota"]
    if typ == "notatnik":
        nb, sk = sc["kto"][:2]
        kl, md, pusty = os.path.join(ZR, "klient"), os.path.join(ZR, "wspolne", "Modele"), os.path.join(TU, "sceny", "pusty.luau.txt")
        pod.update({"RS/" + n: os.path.join(kl, n + ".luau") for n in ("Notatnik", "NotatnikEfekty", "Rzeczy")})
        pod.update({"RS/NotatnikOtwarcia": os.path.join(kl, "NotatnikOtwarcia", "init.luau"), "RS/NotatnikNajlepsze": os.path.join(kl, "NotatnikNajlepsze", "init.luau")})
        pod.update({"RS/NotatnikOtwarcia/Otwarcie%d" % i: os.path.join(kl, "NotatnikOtwarcia", "Otwarcie%d.luau" % i) if nb == "notes%d" % i else pusty for i in range(1, 12)})
        naj = dict(re.findall(r'(\w+) = "(Naj\w+)"', czytaj(kl, "NotatnikNajlepsze", "init.luau")))  # skill → moduł jego własnej sceny; reszta jest pusta, więc cudzy niedokończony moduł niczego tu nie psuje
        pod.update({"RS/NotatnikNajlepsze/" + n: os.path.join(kl, "NotatnikNajlepsze", n + ".luau") if k == sk else pusty for k, n in naj.items()})
        pod.update({"RS/Crycket/Modele": os.path.join(md, "init.luau"), "RS/Crycket/Modele/Notatniki/" + nb: os.path.join(md, "Notatniki", nb + ".luau")})
        at = os.path.join(ZR, "pojedynek", "Ataki", sk)
        pod.update({"RS/Pojedynek/Ataki/%s/%s" % (sk, f[:-5]): os.path.join(at, f) for f in os.listdir(at) if f.startswith("Dane") and f != "DaneKota.luau"})
    return K.sklej(kod, podmien=pod)


liczby = lambda s, t=np.float32: np.array(s.split(), dtype=t) if s else np.zeros(0, t)


def parsuj(plik):
    d = dict(siatki={}, czesci={}, ruch={}, kotwice={}, obrazy={}, uklad=None, barwa={})
    f = 0
    for l in open(plik, encoding="utf-8"):
        s = l.rstrip("\n").split("|")
        z = s[0]
        if z == "M" and len(s) > 6:
            uv = liczby(s[6])
            d["siatki"][s[1]] = dict(roz=liczby(s[2]), w=liczby(s[3]).reshape(-1, 3), t=liczby(s[4], np.int32).reshape(-1, 6), k=liczby(s[5]).reshape(-1, 4), uv=uv.reshape(-1, 6) if len(uv) else None)
        elif z == "I" and len(s) > 3:
            w, h = map(int, s[2].split())
            d["obrazy"][s[1]] = np.frombuffer(bytes.fromhex(s[3]), np.uint8).reshape(h, w, 4)
        elif z == "P" and len(s) > 10:
            nr = int(s[1])
            d["czesci"].setdefault(nr, (s[2], s[3]))
            d["ruch"].setdefault(nr, []).append((f, s[4], liczby(s[5]), liczby(s[6], np.float64), liczby(s[7]), s[8] == "1", s[9], s[10] == "1"))
        elif z == "H" and len(s) == 2:
            d["ruch"][int(s[1])].append((f, None))
        elif z == "F":
            f = int(s[1])
        elif z == "A" and len(s) == 3:
            d["kotwice"].setdefault(s[1], {})[f] = liczby(s[2])
        elif z == "C" and len(s) == 2:
            d["barwa"][f] = liczby(s[1])
        elif z == "U":
            d["uklad"] = liczby(s[1], np.float64)
        elif l.strip():
            print("   ", l.rstrip()[:300])
    return d


def main():
    os.makedirs(WY, exist_ok=True)
    for n in sys.argv[1:] or plan.KOLEJ:
        sc = plan.SCENY[n]
        for wer in ("pion", "poziom") if sc.get("osobno") else ("pion",):
            nn = n + "@" + wer if sc.get("osobno") else n
            p, t = os.path.join(WY, nn + ".luau"), os.path.join(WY, nn + ".txt")
            open(p, "w", encoding="utf-8", newline="\n").write(wejscie(sc, wer))
            t0 = time.time()
            b = P.luau(p, t, 280)
            if b:
                print("BLAD", nn, b[:1800])
            d = parsuj(t)
            d["n"] = sc["n"]
            pickle.dump(d, open(os.path.join(WY, nn + ".pkl"), "wb"))
            print("%s: %.1f s, siatek %d, części %d, wpisów %d, obrazów %s" % (nn, time.time() - t0, len(d["siatki"]), len(d["czesci"]), sum(map(len, d["ruch"].values())), list(d["obrazy"])), flush=True)
            if not b:
                os.remove(t); os.remove(p)


if __name__ == "__main__":
    main()
