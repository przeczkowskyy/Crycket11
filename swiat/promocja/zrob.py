# -*- coding: utf-8 -*-
"""Ikona i miniatura gry na Roblox: scena z aktorów filmu anime i modeli z gry → rysownik filmu (Blender bez okna) → tło i napisy → gotowe pliki. Bez żadnych generatorów obrazów.
PYTHONUTF8=1 python -B swiat/promocja/zrob.py scena <ikona|miniatura>      kod gry poza Studio → robocze/promocja/sceny/<id>.pkl
… zrob.py rysuj <id>          Blender → robocze/promocja/pelny/<id>/0000.png i maska 0000_m.png
… zrob.py zloz <id>           tło, napisy, kopie → robocze/promocja/<id>*.png (składanie: skladanie.py)
… zrob.py wszystko <id>       trzy kroki naraz
… zrob.py nowe <szkic|pelny> <nit|sekret|smoki|zagroda> …    miniatury z warstw (sceny/<id>.warstwy.txt, składa nowe.py); szkic: do robocze/promocja/szkic, nie rusza gotowych
… zrob.py swiaty              jedenaście krain do wachlarza światów na miniaturze (sceny cztery naraz, potem jeden Blender)"""
import os, re, subprocess, sys, tempfile, time, types
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); ANI = os.path.join(KOR, "swiat", "film_anime")
sys.path[:0] = [TU, ANI, os.path.join(KOR, "swiat", "film_promo"), os.path.join(KOR, "narzedzia", "podglad")]
OD = types.ModuleType("odcinek")  # udaje swiat/film_anime/odcinek.py: scena i dodatki stąd, obsada z filmu
OD.NR, OD.WSP, OD.KOR, OD.TU, OD.NAZWA = 0, ANI, KOR, TU, "promocja"
OD.POBRANE, OD.DOM = os.path.join(KOR, "robocze", "film_anime"), os.path.join(KOR, "robocze", "promocja")
OD.FOLDERY = [TU, os.path.join(ANI, "odc2"), ANI]  # postacie z odcinków 1 i 2; odcinek 3 dopiero powstaje
sys.modules["odcinek"] = OD
import scenariusz_promo as SC  # noqa: E402
sys.modules["scenariusz"] = SC


def scena(n):
    import gra_scen as GS
    stare = GS.modele

    def modele():
        m = stare(); lew = os.path.join(KOR, "zrodla", "pojedynek", "Ataki", "lew")
        m.update({"RS/DaneLwa": os.path.join(lew, "DaneLwa.luau"), "RS/DaneGwiazdy": os.path.join(lew, "DaneGwiazdy.luau")})
        at, ob = (os.path.join(KOR, "zrodla", "pojedynek", k) for k in ("Ataki", "Obrony"))
        for k, d, f in (("Pojedynek/Wspolne/Bestia", "bracia", "Bestia"), ("Pojedynek/Wspolne/DaneBestii", "bracia", "DaneBestii"), ("DaneRudy", "bracia", "DaneKota"), ("DaneBrata", "bracia", "DaneBrata"), ("DaneJadeitu", "smoki", "DaneJadeitu"),
                        ("DaneKarmazynu", "smoki", "DaneKarmazynu"), ("DaneCzlonow", "smoki", "DaneCzlonow")): m["RS/" + k] = os.path.join(at, d, f + ".luau")
        m["RS/DaneDzwonu"] = os.path.join(ob, "dzwon", "DaneDzwonu.luau")
        sc = os.path.join(TU, "sceny", n + ".luau.txt"); t = open(sc, encoding="utf-8").read() if os.path.exists(sc) else ""  # buty, bramki i notatniki: tylko te, o które prosi scena
        for g, i in re.findall(r'A\.rzecz\("(\w+)", "(\w+)"', t) + [("Buty", i) for i in ["Lustro"] + re.findall(r'A\.buty\(\w+, "(\w+)"', t)]:
            m["RS/Crycket/Modele"] = os.path.join(KOR, "zrodla", "wspolne", "Modele", "init.luau")
            m["RS/Crycket/Modele/%s/%s" % (g, i)] = os.path.join(KOR, "zrodla", "wspolne", "Modele", g, i + ".luau")
        return m
    GS.modele = modele; os.makedirs(GS.WY, exist_ok=True)
    if "__" in n:  # warstwa miniatury: ten sam plik sceny, inne WAR; plik warstwy jest tylko na czas liczenia
        a, b = n.split("__"); p = os.path.join(TU, "sceny", n + ".luau.txt"); w = open(os.path.join(TU, "sceny", a + ".warstwy.txt"), encoding="utf-8").read()
        open(p, "w", encoding="utf-8", newline="\n").write('local WAR = "%s"; ' % b + w)
        try: return GS.zrob(n)
        finally: os.remove(p)
    if not n.startswith("swiat_"): return GS.zrob(n)
    p = os.path.join(TU, "sceny", n + ".luau.txt"); k = SC.KADRY.get(n[6:], SC.KADRY["_"])  # kraina ze wzoru; plik jest tylko na czas liczenia
    w = open(os.path.join(TU, "sceny", "swiat.wzor.txt"), encoding="utf-8").read().replace('"ID"', '"%s"' % n[6:])
    for a, b in zip(("KX", "KY", "KZ", "CX", "CY", "CZ"), k): w = w.replace(a, str(b))
    open(p, "w", encoding="utf-8", newline="\n").write(w)
    try: return GS.zrob(n)
    finally: os.remove(p)


def swiaty(ktore=()):
    ids, bie = ["swiat_" + k for k in (ktore or SC.KRAINY)], []
    for n in ids:
        while sum(p.poll() is None for p in bie) >= 4: time.sleep(.05)
        bie.append(subprocess.Popen([sys.executable, "-B", os.path.abspath(__file__), "scena", n], stdin=subprocess.DEVNULL))
    return all([p.wait() == 0 for p in bie]) and rysuj(*ids)


def rysuj(*n, jak="pelny"):
    import rysuj as R
    R.ROZ["pelny"] = SC.ROZMIARY[n[0]]; R.ROZ["szkic"] = (1920, 1080); R.TU = TU  # nasz obraz_blender.py: ten sam rysownik, inne światła
    sys.argv = ["rysuj.py", jak, *n, "--od-nowa"]
    return R.main() == 0


def nowe(jak, *ids):  # ids: miniatura albo jedna warstwa (nit__a)
    import nowe as NW
    war = [w for i in ids for w in ([i] if "__" in i else ["%s__%s" % (i, k) for k in SC.NOWE[i]])]; bie = [subprocess.Popen([sys.executable, "-B", os.path.abspath(__file__), "scena", w], stdin=subprocess.DEVNULL) for w in war]
    if not all([p.wait() == 0 for p in bie]) or not rysuj(*war, jak=jak): return False
    ok = all([NW.zloz(i, jak) for i in dict.fromkeys(i.split("__")[0] for i in ids)])
    if jak == "pelny" and all(os.path.exists(os.path.join(OD.DOM, "miniatura_%s.png" % i)) for i in SC.NOWE): print(NW.plansza())
    return ok


def zloz(n):
    import skladanie
    return skladanie.zloz(n)


if __name__ == "__main__":
    os.chdir(KOR); co, ids = sys.argv[1], sys.argv[2:]; ok = True
    if co == "nowe": sys.exit(0 if nowe(*ids) else 1)
    if co == "swiaty": sys.exit(0 if swiaty(ids) else 1)
    for n in ids:
        for k in ("scena", "rysuj", "zloz") if co == "wszystko" else (co,):
            ok = ok and globals()[k](n) is not False
    sys.exit(0 if ok else 1)
