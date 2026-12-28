# -*- coding: utf-8 -*-
"""Cały samouczek poza Studio tak, jak widzi go gracz: prawdziwy plac, łąka, bramka treningowa, zagroda i Two na trawie, a na tym prawdziwy HUD z dymkiem.
Kroki prowadzi podłączenie wycięte z init.client.luau (Samouczek.luau, Przewodnik.luau), a sztuczny gracz robi to, o co prosi Two (samouczek_swiat.luau, samouczek_hud.luau).
python -B narzedzia/podglad/podglad_samouczka.py --plansza <folder poza repo> [--urzadzenia tel,pc,pad]     każdy krok i każde późniejsze zdanie na trzech ekranach: plansza_tel.jpg, plansza_pc.jpg, plansza_pad.jpg i osobne obrazy
python -B narzedzia/podglad/podglad_samouczka.py --film <plik.mp4 poza repo> [--fps 12] [--urzadzenia tel] [--od 0] [--do 999]     to samo jako film (bez strzału i kapsuły)
Nie pokazuje obrońców, napisów na tabliczkach ani prawdziwego światła. Potrzebny node, ffmpeg i program luau (narzedzia/bin); idzie jednym procesem na raz, z niskim priorytetem."""
import json, os, re, shutil, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad_ekranu as E
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
NISKI = {"creationflags": 0x4000} if os.name == "nt" else {}
EKRANY = {"tel": (667, 375, True, False), "pc": (1280, 720, False, False), "pad": (1280, 720, False, True)}
NUMER = {"tel": 1, "pc": 2, "pad": 3}  # kolejność w samouczek_swiat.luau
SW = (1280, 720)  # świat do planszy rysuje się raz: telefon ma te same proporcje; do filmu mniejszy, bo kadrów są setki


def luau(kod, tmp, nazwa, limit=1500):
    p, d = os.path.join(tmp, nazwa + ".luau"), os.path.join(tmp, nazwa + ".txt")
    open(p, "w", encoding="utf-8", newline="\n").write(kod)
    with open(d, "w", encoding="utf-8") as f:
        r = subprocess.run([E.luau(), "--codegen", "-O2", p], stdout=f, stderr=subprocess.PIPE, text=True, encoding="utf-8", timeout=limit, **NISKI)
    if r.stderr or r.returncode:
        print(open(d, encoding="utf-8").read()[-600:])
        sys.exit("BŁĄD (numery wierszy dotyczą %s)\n%s" % (p, r.stderr[:2500]))
    return d


def swiat(tmp, film, od, do, roz):  # → [(numer, tabela)], obrazy świata w tmp
    z = K.ZR
    podmien = {"RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"], "RS/Crycket/Modele": os.path.join(z, "wspolne", "Modele", "init.luau"),
               "RS/Crycket/Modele/Bramki/bramka01": os.path.join(z, "wspolne", "Modele", "Bramki", "bramka01.luau")}
    for n in ("Przewodnik", "Samouczek", "Trening", "Rzeczy"):
        podmien["RS/" + n] = os.path.join(z, "klient", n + ".luau")
    glowa = "local SZER, WYS, FILM, FILM_OD, FILM_DO = %d, %d, %s, %s, %s\n" % (roz + (film or "nil", od, do))
    d = luau(K.sklej("do\n" + glowa + E.wklej("\n" + E.tekst(os.path.join(TU, "samouczek_swiat.luau"))) + "\nend", podmien=podmien), tmp, "swiat")
    kadry = []
    with open(d, encoding="utf-8") as f, open(d + ".tylko", "w", encoding="utf-8") as g:
        for l in f:
            if l.startswith("H|"):
                kadry.append(l.rstrip("\n").split("|", 2)[1:])
            elif not l.startswith("KADR"):
                g.write(l)
    os.remove(d)
    print("świat: %d kadrów" % len(kadry), flush=True)
    r = subprocess.run(["node", "--max-old-space-size=3000", os.path.join(TU, "maluj.js"), d + ".tylko", tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8", **NISKI)
    if r.returncode or r.stderr:
        sys.exit("maluj.js: " + r.stderr[:800])
    os.remove(d + ".tylko")
    return kadry


def interfejs(tmp, kadry, urz, film):  # → kolejne (nazwa, w, h, warstwy)
    s = "local V3, FILM, KADRY, URZADZENIA = Vector3.new, %s, {}, { %s }\n" % (
        "true" if film else "nil", ", ".join('{ "%s", %d, %d, %d, %s, %s }' % ((u, NUMER[u]) + EKRANY[u][:2] + tuple("true" if b else "false" for b in EKRANY[u][2:])) for u in urz))
    s += "".join("KADRY[%s] = (function() return %s end)()\n" % (n, t) for n, t in kadry)  # osobna funkcja na kadr: jedna nie pomieściłaby tylu stałych
    p = os.path.join(tmp, "hud_scena.luau")
    open(p, "w", encoding="utf-8", newline="\n").write(s + E.tekst(os.path.join(TU, "samouczek_hud.luau")))
    with open(luau(E.sklej(p), tmp, "hud"), encoding="utf-8") as f:
        for l in f:
            if l.startswith("Z|"):
                _, n, w, h, j = l.split("|", 4)
                yield n, int(w), int(h), j
            elif l.strip():
                print(l.rstrip())


def zloz(tmp, nr, w, h, j, wyj):
    im = E.tlo_gry(w * E.S, h * E.S, os.path.join(tmp, "k%04d.ppm" % nr))
    for k in json.loads(j):
        E.rysuj(im, k)
    im = im.convert("RGB")
    return im if im.size == wyj else im.resize(wyj, Image.LANCZOS)


def karta(roz, tekst):  # w filmie zamiast scen, które się nie zmieniły
    im = Image.new("RGB", roz, (24, 18, 52))
    ImageDraw.Draw(im).text((roz[0] // 2, roz[1] // 2), tekst, font=ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", 40), fill=(255, 214, 84), anchor="mm")
    return im.tobytes()


def main():
    a = sys.argv[1:]
    op = {"--urzadzenia": "", "--fps": "12", "--od": "0", "--do": "999"}
    for k in list(op):
        if k in a:
            i = a.index(k)
            op[k] = a[i + 1]
            del a[i:i + 2]
    if len(a) != 2 or a[0] not in ("--plansza", "--film"):
        sys.exit(__doc__)
    t0, film, wy = time.time(), a[0] == "--film", os.path.abspath(a[1])
    urz = (op["--urzadzenia"] or ("tel" if film else "tel,pc,pad")).split(",")
    tmp = tempfile.mkdtemp(prefix="c11_samouczek_")
    E.S = 2
    kadry = swiat(tmp, op["--fps"] if film else None, op["--od"], op["--do"], (960, 540) if film else SW)
    print("%.0f s: świat narysowany" % (time.time() - t0), flush=True)
    if film:
        roz = (1280, 720)
        ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % roz, "-r", op["--fps"], "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", wy], stdin=subprocess.PIPE, **NISKI)
        n, chwile = 0, [float(re.search(r'\["t"\]=([\d.]+)', k[1])[1]) for k in kadry]
        for nazwa, w, h, j in interfejs(tmp, kadry, urz[:1], True):
            if n and chwile[n] - chwile[n - 1] > 0.6:
                ff.stdin.write(karta(roz, "strzał i kapsuła bez zmian") * round(1.2 * float(op["--fps"])))
            ff.stdin.write(zloz(tmp, int(nazwa), w, h, j, roz).tobytes())
            n += 1
        ff.stdin.close()
        ff.wait()
        print("film: %d klatek" % n)
    else:
        os.makedirs(wy, exist_ok=True)
        zdj = {u: [] for u in urz}
        for nazwa, w, h, j in interfejs(tmp, kadry, urz, False):
            nr, u = nazwa.split("_")
            im = zloz(tmp, int(nr), w, h, j, (w, h))
            im.save(os.path.join(wy, nazwa + ".png"))
            zdj[u].append(im)
        for u, l in zdj.items():
            kol, w, h = (4, 667, 375) if u == "tel" else (4, 800, 450)
            pl = Image.new("RGB", (kol * (w + 6) - 6, -(-len(l) // kol) * (h + 6) - 6), (255, 255, 255))
            for i, im in enumerate(l):
                pl.paste(im if im.size == (w, h) else im.resize((w, h), Image.LANCZOS), (i % kol * (w + 6), i // kol * (h + 6)))
            pl.save(os.path.join(wy, "plansza_%s.jpg" % u), quality=90)
            print("plansza_%s.jpg: %d kadrów, %s" % (u, len(l), pl.size))
    shutil.rmtree(tmp, ignore_errors=True)
    print("%.0f s → %s" % (time.time() - t0, wy))


if __name__ == "__main__":
    main()
