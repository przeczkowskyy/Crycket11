# -*- coding: utf-8 -*-
"""Sceny filmu anime: uruchamia prawdziwy kod gry poza Studio razem z biblioteką aktorów i zapisuje ruch każdej części dla Blendera i szybkiego podglądu.
PYTHONUTF8=1 python -B swiat/film_anime/gra_scen.py [id …]     → robocze/film_anime/sceny/<id>.pkl (opis pól: SCENARIUSZ.md); bez id: wszystkie sceny, które są napisane
Scena to sceny/<id>.luau.txt doklejona do aktorzy.luau.txt. Modele: obsada/<id>.luau (nowe postacie) i zwierzaki z gry. Błąd programu luau wypisuje się z numerem wiersza sceny."""
import json, os, pickle, re, sys, time
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "narzedzia", "podglad")]
import odcinek as OD  # noqa: E402  (przed scenariuszem: wybiera odcinek)
import podglad as P, podglad_kapsuly as K  # noqa: E402
import scenariusz as SC  # noqa: E402
WY = os.path.join(OD.DOM, "sceny")
OBS = [os.path.join(k, "obsada") for k in reversed(OD.FOLDERY)]  # postać z folderu odcinka ma pierwszeństwo
czytaj = lambda *s: open(os.path.join(*s), encoding="utf-8").read()
ZASTEPCY = dict(pisklak="pingwin", mama="pingwin", kapsula="kapsula_lodowiec")  # zwierzak z gry gra za postać, której obsada jeszcze nie zrobiła
WARSTWY = getattr(SC, "WARSTWY", {})  # druga warstwa kadru: ta sama długość i te same klatki co scena, do której należy


def naglowek(n):
    s = SC.SCENY[WARSTWY.get(n, n)]
    zd = ", ".join("%s = %d" % (a, f - s["od"]) for f, a, _ in SC.ZDARZENIA)
    gl = {g["id"]: dict(od=g["od"], do=g["do"]) for g in SC.GLOSY}
    p = os.path.join(OD.DOM, "dzwiek", "glosy.json")
    if os.path.exists(p):
        try:
            d = json.load(open(p, encoding="utf-8"))
            for i, g in d.items():
                if i in gl:
                    gl[i] = dict(od=g["od"], do=g["do"], x=g["glosnosc"])
        except (ValueError, OSError, KeyError, AttributeError) as e:
            print("glosy.json:", e)
    g = ", ".join("%s = { od = %d, do_ = %d%s }" % (i, v["od"] - s["od"], v["do"] - s["od"], ", x = { %s }" % ", ".join("%.2f" % q for q in v["x"]) if "x" in v else "") for i, v in gl.items())
    p, dz = os.path.join(OD.TU, "sonar.json"), ""
    if os.path.exists(p):  # odcinek 5: chwile, w które trafiają dźwięki (gasnące lampy, kontury, złote oczy…): DZWIEKI5[scena][nazwa] = { klatki sceny }
        with open(p, encoding="utf-8") as o:
            q = json.load(o)["chwile"]
        w = {}
        for k, v in q.items():
            for i, z in [(k, z) for z in v] if isinstance(v, list) else [("%s_%s" % (a, b), z) for a, c in v.items() for b, z in c.items()]:
                w.setdefault(z.get("scena") or SC.gdzie(z["klatka"])[0], {}).setdefault(i, []).append(z["w_scenie"])
        dz = 'local SWIATLO5 = "%s"\n' % (s["swiatlo"] or "") + "local DZWIEKI5 = { %s }\n" % ", ".join("%s = { %s }" % (a, ", ".join("%s = { %s }" % (b, ", ".join("%g" % x for x in c)) for b, c in v.items())) for a, v in w.items())
    return 'local ID, N, OD = "%s", %d, %d\nlocal UJECIA = { %s }\nlocal ZD = { %s }\nlocal GLOS = { %s }\n%s' % (n, s["n"], s["od"], ", ".join(map(str, s["ujecia"])), zd, g, dz)


def modele():
    pod = {"RS/DaneKlebka": os.path.join(K.ZR, "pojedynek", "Ataki", "klebek", "DaneKlebka.luau"),
           "RS/DaneRoju": os.path.join(K.ZR, "pojedynek", "Ataki", "skrzydla", "DaneRoju.luau"),  # małe motyle (odcinek 2)
           "RS/DaneLwa": os.path.join(K.ZR, "pojedynek", "Ataki", "lew", "DaneLwa.luau"),  # Supernova Lion (odcinek 4)
           "RS/DaneGwiazdy": os.path.join(K.ZR, "pojedynek", "Ataki", "lew", "DaneGwiazdy.luau")}
    for k in OBS:
        for f in os.listdir(k) if os.path.isdir(k) else ():
            if f.endswith(".luau"):
                pod["RS/Crycket/Zwierzaki/Dane/" + f[:-5]] = os.path.join(k, f)
    for a, b in {**ZASTEPCY, **getattr(SC, "ZASTEPCY", {})}.items():
        pod.setdefault("RS/Crycket/Zwierzaki/Dane/" + a, os.path.join(K.ZR, "wspolne", "Zwierzaki", "Dane", b + ".luau"))
    return pod


liczby = lambda s, t=np.float32: np.array(s.split(), dtype=t) if s else np.zeros(0, t)


def parsuj(plik):
    d = dict(siatki={}, czesci={}, ruch={}, kotwice={}, obrazy={}, uklad=None, barwa={}, swiatlo={}, slonce={}, lampy={})
    kam, reszta, f = {}, [], 0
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
        elif z == "F" and len(s) == 2:
            f = int(s[1])
        elif z == "A" and len(s) == 3:
            d["kotwice"].setdefault(s[1], {})[f] = liczby(s[2])
        elif z == "C" and len(s) == 2:
            d["barwa"][f] = liczby(s[1])
        elif z == "U" and len(s) == 2:
            d["uklad"] = liczby(s[1], np.float64)
        elif z == "K" and len(s) == 3:
            kam[int(s[1])] = liczby(s[2], np.float64)
        elif z == "S" and len(s) == 3:
            d["swiatlo"][int(s[1])] = s[2]
        elif z == "D" and len(s) == 3:
            d["slonce"][int(s[1])] = liczby(s[2], np.float64)
        elif z == "W" and len(s) == 4:
            d["lampy"].setdefault(s[1], {})[int(s[2])] = liczby(s[3], np.float64)
        elif z == "E" and len(s) > 2:  # odcinek 5: dźwięki, kontury i mgła (obraz_ciemnosc.py)
            d.setdefault("ciemnosc", []).append(s[1:])
        elif l.strip():
            reszta.append(l.rstrip()[:300])
    d["kamera"] = np.array([kam[i] for i in sorted(kam)]) if kam else None
    if d["uklad"] is None:
        d["uklad"] = np.array([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1.0])
    return d, reszta


def zrob(n):
    kod = czytaj(KOR, "swiat", "film_promo", "zrzut.luau") + "\n" + naglowek(n) + czytaj(TU, "aktorzy.luau.txt") + "\n"
    for k in reversed(OD.FOLDERY):  # dodatki odcinków (aktorzy_*.luau.txt), od najstarszego: każdy plik dokłada swoje do tabeli A
        for d in sorted(q for q in os.listdir(k) if q.startswith("aktorzy_") and q.endswith(".luau.txt")):
            kod += "do " + czytaj(k, d) + "\nend\n"
    kod = K.sklej(kod, podmien=modele())
    pierwszy = kod.count("\n") + 1
    p, t = os.path.join(WY, n + ".luau"), os.path.join(WY, n + ".txt")
    # scena jest osobną funkcją: luau mieści najwyżej 200 zmiennych lokalnych w jednej
    open(p, "w", encoding="utf-8", newline="\n").write(kod + "(function() " + czytaj(OD.TU, "sceny", n + ".luau.txt") + "\nend)()\n")
    t0 = time.time()
    b = P.luau(p, t, 420)
    d, reszta = parsuj(t)
    for l in reszta[:12]:
        print("   ", l)
    if b:
        b = re.sub(r"%s\.luau:(\d+)" % re.escape(n), lambda m: "%s, wiersz %d" % (("sceny/" + n, int(m[1]) - pierwszy + 1) if int(m[1]) >= pierwszy else ("biblioteka", int(m[1]))), b)
        print("BLAD", n, b[:2200])
        return False
    ile = SC.SCENY[WARSTWY.get(n, n)]["n"]
    if d["kamera"] is None or len(d["kamera"]) != ile:
        print("BLAD", n, "kamera ma", None if d["kamera"] is None else len(d["kamera"]), "klatek, a scena", ile)
        return False
    d["n"], d["id"] = ile, n
    q = os.path.join(WY, n + ".pkl")
    pickle.dump(d, open(q + ".nowy", "wb")); os.replace(q + ".nowy", q)
    grupy = {}
    for a, g in d["czesci"].values():
        k = "/".join(g.split("/")[:2]); grupy[k] = grupy.get(k, 0) + 1
    print("%s: %.1f s, części %d, wpisów %d, lamp %d; %s" % (n, time.time() - t0, len(d["czesci"]), sum(map(len, d["ruch"].values())), len(d["lampy"]), ", ".join("%s %d" % x for x in sorted(grupy.items()) if not x[0].startswith("tlo/"))), flush=True)
    os.remove(p); os.remove(t)
    return True


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True)
    ids = sys.argv[1:] or [n for n in [*SC.KOLEJ, *WARSTWY] if os.path.exists(os.path.join(OD.TU, "sceny", n + ".luau.txt"))]
    sys.exit(0 if all([zrob(n) for n in ids]) else 1)
