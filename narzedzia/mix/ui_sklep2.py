#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Druga część grafiki sklepu za Robux: atlasy C11UISklepB1.png … i tabela zrodla/wspolne/AtlasSklep2.luau (paczki, nagroda za grupę, kręcące się ikony, ruchome banery).
PYTHONUTF8=1 python -B narzedzia/mix/ui_sklep2.py [--plansza plik.png]
Rysunki z Blendera bierze gotowe z swiat/sklep_baner/obrazki (robi je swiat/sklep_baner/zrob.py), warstwy strzału z swiat/midas/warstwy; karty, połysk i 2X rysuje tutaj. Blendera nie potrzebuje.
Osobno od ui_sklep.py i pod inną nazwą, bo tamten przy zapisie kasuje wszystkie C11UISklep<liczba>.png. Wgranie: narzedzia/wgraj_obrazki.py.
Tabela: { arkusz, x, y, szerokość, wysokość, ile jednostek ekranu ma piksel pliku }. Film: wymiary JEDNEJ klatki, następne leżą w prawo po `wRzedzie`, dalej w kolejnych rzędach. gladkie = true: obrazek bez siatki pikseli (ResampleMode Default)."""
import hashlib, json, os, re, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ui import C11, CZARNA, GRANAT, N, OUT, Plotno, WNEKA, WSP, ZLOTA, obrys, szwy, wypustki  # noqa: E402
from ui_sklep import CZERWONA, FIOLETOWA, mieszaj, ramka, rysunek  # noqa: E402

BANER = os.path.join(C11, "swiat", "sklep_baner")
MIDAS = os.path.join(C11, "swiat", "midas", "warstwy")
NAZWA = "C11UISklepB"
FILMY = {"kula": (8, 24, 12), "moneta": (8, 16, 14), "piorun": (8, 24, 16), "kapitan": (8, 12, 9), "chorag": (8, 8, 8), "iskra": (6, 6, 10), "zloto": (4, 4, 8)}  # ile w rzędzie w pliku, klatek, na sekundę


def rys(n):
    return np.asarray(Image.open(os.path.join(BANER, "obrazki", n + ".png")).convert("RGBA")).copy()


# ---------------------------------------------------------------- karty (piksel = 4 jednostki)
def promienie_pola(c, x0, x1, y0, y1, cx, cy, tlo, jas, klin=18.0):
    for y in range(y0, y1):
        for x in range(x0, x1):
            k = int((np.degrees(np.arctan2(y - cy + .5, x - cx + .5)) + 360) // klin)
            c.pole(x, y, 1, 1, jas if k % 2 else tlo)


def karta_paczki(p, szer=76, wys=47):
    """304 × 188 jednostek: u góry jasny pasek na nazwę, z lewej promienie pod ikoną (środek 58, 82), z prawej ciemne pole na liczbę, dół spokojny (staje tam przycisk)"""
    w, h = szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 5, w - 5, 12, 4, p)
    r = ramka(w, h - 2, p, GRANAT)
    c.a[2:][r.a[..., 3] > 0] = r.a[r.a[..., 3] > 0]
    c.pole(1, 2, w - 2, 6, p["M"])  # pasek nazwy
    c.pole(1, 2, w - 2, 1, p["W"])
    c.pole(1, 6, w - 2, 1, p["C"])
    c.pole(1, 7, w - 2, 1, p["D"])
    g = 26
    promienie_pola(c, 1, g, 8, h - 2, 13.5, 19.5, mieszaj(p["C"], p["D"], .30), mieszaj(p["C"], p["M"], .55))
    c.pole(g, 8, 1, h - 10, p["M"])
    c.pole(g + 1, 8, 1, h - 10, p["D"])
    c.pole(g + 2, 8, w - g - 4, 1, WNEKA)
    for x in szwy(0, w, 13):
        c.pole(x, h - 2, 1, 2, p["C"])
    return obrys(c.a)


def karta_grupy(szer=116, wys=33):
    """464 × 132 jednostki w barwach klubu: fiolet, złote wypustki, u dołu pas szalika; pole obrazka z promieniami ma środek (70, 68)"""
    p, w, h = FIOLETOWA, szer - 2, wys - 2
    c = Plotno(w, h)
    wypustki(c, 5, w - 5, 12, 4, ZLOTA)
    r = ramka(w, h - 2, p, GRANAT)
    c.a[2:][r.a[..., 3] > 0] = r.a[r.a[..., 3] > 0]
    g = 32
    promienie_pola(c, 2, g, 4, h - 2, 16.5, 16, mieszaj(p["C"], p["D"], .35), mieszaj(p["C"], p["M"], .55))
    c.pole(g, 4, 1, h - 6, ZLOTA["M"])
    c.pole(g + 1, 4, 1, h - 6, p["D"])
    c.pole(g + 2, 4, w - g - 4, 1, WNEKA)
    for x in range(g + 2, w - 2):  # szalik: skośne pasy
        for y in range(h - 5, h - 2):
            k = (x + y) // 3 % 3
            c.pole(x, y, 1, 1, mieszaj(ZLOTA["C"], p["D"], .35) if k == 2 else mieszaj(p["C"], p["D"], .5))
    for x in szwy(0, w, 13):
        c.pole(x, h - 2, 1, 2, p["C"])
    return obrys(c.a)


def blask(szer=12, wys=16):
    """skośny pas światła: szeroki i obok wąski, skos schodkami; czysta biel, krycie i ruch daje kod"""
    o = np.zeros((wys, szer, 4), np.uint8)
    o[..., :3] = 255
    for y in range(wys):
        x = (wys - 1 - y) // 3
        o[y, x:x + 4, 3] = 255
        o[y, x + 5:x + 6, 3] = 255
    return o


# ikonki zakładek rysowane piksel po pikselu, bo w 16 × 16 bryła jest za drobna
KOL = dict(w=(255, 251, 208), j=(255, 230, 132), m=(255, 194, 42), c=(238, 154, 24), d=(184, 96, 12), k=(122, 58, 16), b=(92, 132, 244), B=(140, 172, 255), D=(36, 64, 176), E=(26, 44, 128),
           r=(238, 58, 90), W=(255, 255, 255), s=(208, 196, 224), o=(204, 132, 64), O=(168, 96, 48), P=(124, 64, 36))
ZAKL = {
    "zakl_orbs": ["...w..ww..w...", "..wjmwjjmwmc..", "..jjmmrrmmmc..", "..BbDjjmcDbD..", ".BBbbjjmcbbDE.", "BBbbbjjmcbbbDE", "wjjjjjjjmmmmcc", "jmmmjwwwwjmmmc", "WWsWjkjkjmWsWW", ".bbbjjkkjmbbD.", ".Dbbckkkkcbbd.".replace("d", "E"),
                  "..DDbccccDDE..", "...jjmmmmcc...", ".....cccc....."],
    "zakl_packs": ["..............", ".wjjjjjjjjjjc.", "wjooooooooooOc", "joOOOOOOOOOOPd", "jcccccccccccdd", "kwjwkjwjkwjmkk", "wjjmwjjjmwjjmc", "jccccwjjmccccd", "jooocjkkmcOOPd", "joooocjmcOOOPd", "jooooocccOOOPd", "jOOOOOOOOOOPPd", "ccccccccccccdd", ".............."][1:13],
    "zakl_x2": ["......ww......", ".....wjjm.....", "....wjjmmm....", "...wjjmmmmc...", "..wjjmmmmmmc..", ".wjjmmccmmmmc.", "wjjmmcwwcmmmmc", "jjmmcwjjmcmmcc", "ddcdwjjmmmcddd", "...wjjmmmmc...", "..wjjmmmmmmc..", ".wjjmmccmmmmc.", "jjjmmcddcmmmcc", "dddcdd..ddcddd"],
}
# iskra: rośnie w gwiazdkę z czterema ramionami i gaśnie (klatki 7 × 7)
ISKRA = ["......., ......., ......., ...w..., ......., ......., .......", "......., ......., ...j..., ..jwj.., ...j..., ......., .......", "......., ...j..., ...w..., .jwwwj., ...w..., ...j..., .......",
         "...m..., ...j..., ..jwj.., mjwwwjm, ..jwj.., ...j..., ...m...", "......., ...m..., ...j..., .mjwjm., ...j..., ...m..., .......", "......., ......., ...m..., ..mjm.., ...m..., ......., ......."]


def rysunek_bez(w):  # sam rysunek, bez obrysu
    return np.array([[KOL[c] + (255,) if c in KOL else (0, 0, 0, 0) for c in r] for r in w], np.uint8)


# ---------------------------------------------------------------- strzał premium: warstwy z swiat/midas (gładkie, własne klocki)
def midas():
    """nazwa → obrazek w skali 1,25 piksela na jednostkę (kadr 2048 × 578 ma na ekranie 819 × 231); tło: jeden piksel na klocek"""
    o = {}
    if not os.path.exists(os.path.join(MIDAS, "warstwy.json")):
        return o
    for n in ("lapa", "pilka", "kot", "napis"):
        im = Image.open(os.path.join(MIDAS, n + ".png")).convert("RGBA")
        o[n] = im.convert("RGBa").resize((im.width // 2, im.height // 2), Image.LANCZOS).convert("RGBA")
    im = Image.open(os.path.join(MIDAS, "trawa.png")).convert("RGBA")
    o["trawa"] = im.convert("RGBa").resize((1020, im.height // 2), Image.LANCZOS).convert("RGBA")
    return {k: np.asarray(v).copy() for k, v in o.items()}


def midas_male():
    """dodatki do ruchu: obracająca się moneta (klatki 1, 2, 3, 2 odbita), złoty pył i białe sylwetki łapy i napisu, po których przechodzi światło"""
    def wez(n):
        return Image.open(os.path.join(MIDAS, n + ".png")).convert("RGBA")

    def mniej(im, w, h):
        return np.asarray(im.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")).copy()
    kl = []
    for n, odb in (("moneta1", 0), ("moneta2", 0), ("moneta3", 0), ("moneta2", 1)):
        im = wez(n)
        t = Image.new("RGBA", (201, 188))
        t.paste(im.transpose(Image.FLIP_LEFT_RIGHT) if odb else im, ((201 - im.width) // 2, 0))
        kl.append(mniej(t, 68, 64))
    o = {"moneta": np.hstack(kl), "iskry": mniej(wez("iskry"), 256, 216)}
    for n, m in (("lapa", (152, 132)), ("napis", (224, 103))):
        a = np.asarray(wez(n)).astype(int)
        jasne = (a[..., 3] > 235) & (a[..., :3].max(2) > 118)  # bez obrysu, cienia i poświaty
        b = np.full(a.shape, 255, np.uint8)
        b[..., 3] = np.where(jasne, 255, 0)
        s_ = np.asarray(Image.fromarray(b[..., 3]).resize(m, Image.BOX))
        o["blik_" + n] = np.dstack([np.full(s_.shape + (3,), 255, np.uint8), s_])
    return o


def midas_tlo(n):
    a = np.asarray(Image.open(os.path.join(MIDAS, n + ".png")).convert("RGB"))
    h, w = 35, 124
    ys, xs = ((np.arange(h) + .5) * a.shape[0] / h).astype(int), ((np.arange(w) + .5) * a.shape[1] / w).astype(int)
    return np.dstack([a[ys][:, xs], np.full((h, w), 255, np.uint8)])


# ---------------------------------------------------------------- spis: nazwa → (grupa arkusza, obrazek, powiększenie w pliku, jednostek na piksel pliku, dodatki)
def czesci():
    s = {}

    def dod(gr, n, o, P, jed, **k):
        s[n] = (gr, o, P, jed, k)
    # 1: ikony, karty, małe filmy (piksel pliku × 4: każdy piksel rysunku to cały blok kompresji)
    for n in ("lapki1", "lapki2", "lapki3", "moc1", "moc2", "moc3", "prezent", "szczescie30", "klub", "zw_kapitan", "zakl_strike", "zakl_free"):
        dod(1, n, rys(n), 4, .5)
    for n, w in ZAKL.items():
        dod(1, n, rysunek(w, KOL), 4, .5)
    dod(1, "karta_lapki", karta_paczki(ZLOTA), 4, 1)
    dod(1, "karta_moc", karta_paczki(CZERWONA), 4, 1)
    dod(1, "karta_grupa", karta_grupy(), 4, 1)
    dod(1, "blask", blask(), 4, 1)
    for n in ("moneta", "piorun"):
        dod(1, "film_" + n, rys("film_" + n), 4, .5, film=FILMY[n])
    dod(1, "film_iskra", np.hstack([rysunek_bez([w.strip() for w in k.split(",")]) for k in ISKRA]), 4, .5, film=FILMY["iskra"])
    # 2: sala tronowa i kula (× 2), 3: stadion i Captain Corgi (× 2)
    dod(2, "film_kula", rys("film_kula"), 2, 1, film=FILMY["kula"])
    dod(2, "b_kula_flaga", rys("b_kula_flaga"), 2, 1, film=FILMY["chorag"])
    for n in ("dal", "obloki1", "obloki2", "kolumna", "podium", "niebo"):
        dod(2, "b_kula_" + n, rys("b_kula_" + n), 2, 1)
    dod(2, "b_kula_blask", rys("b_kula_blask"), 2, 2)
    for i in (1, 2, 3):
        dod(2, "b_promien%d" % i, rys("b_promien%d" % i), 2, 2)
    dod(3, "film_kapitan", rys("film_kapitan"), 2, 1, film=FILMY["kapitan"], rzad=6)
    for n in ("niebo", "trybuna", "rzad1a", "rzad1b", "rzad2a", "rzad2b", "rzad3", "bandy", "murawa", "reflektor"):
        dod(3, "b_grupa_" + n, rys("b_grupa_" + n), 2, 1)
    for i in (1, 2):
        dod(3, "b_grupa_snop%d" % i, rys("b_grupa_snop%d" % i), 2, 2)
    dod(3, "b_cien", rys("b_cien"), 2, 1)
    # 4: strzał premium
    for n, o in midas().items():
        dod(4, "b_midas_" + n, o, 1, .8, gladkie=True)
    if os.path.exists(os.path.join(MIDAS, "tlo3.png")):
        m = midas_male()
        dod(4, "b_midas_moneta", m["moneta"], 1, .8, gladkie=True, film=FILMY["zloto"])
        dod(4, "b_midas_iskry", m["iskry"], 1, 1, gladkie=True)
        dod(4, "b_midas_blik_lapa", m["blik_lapa"], 1, 1.6, gladkie=True)
        dod(4, "b_midas_blik_napis", m["blik_napis"], 1, 1.6, gladkie=True)
        for i, n in enumerate(("tlo", "tlo2", "tlo3")):
            dod(4, "b_midas_tlo%d" % (i + 1), midas_tlo(n), 4, 1.9)
    return s


def klatki(o, film):  # arkusz z pliku → lista klatek
    rz, ile, _ = film
    w, h = o.shape[1] // min(rz, ile), o.shape[0] // -(-ile // rz)
    return [o[i // rz * h:i // rz * h + h, i % rz * w:i % rz * w + w] for i in range(ile)]


def uloz(s, B=1024):
    """układa części w wolnych prostokątach (największe najpierw, najciaśniejsze miejsce); każda zaczyna się na wielokrotności 4 (blok kompresji), odstęp 4.
    → nazwa: (arkusz, x, y, obrazek w pikselach pliku, wRzedzie)"""
    wynik, nr = {}, 0
    g4 = lambda v: (v + 3) // 4 * 4
    for gr in sorted({v[0] for v in s.values()}):
        el = []
        for n, (g, o, P, _, k) in s.items():
            if g != gr:
                continue
            if "film" in k:
                kl = klatki(o, k["film"])
                h, w = kl[0].shape[0] * P, kl[0].shape[1] * P
                rz = min(len(kl), B // w, k.get("rzad", 99))
                a = np.zeros((-(-len(kl) // rz) * h, rz * w, 4), np.uint8)
                a[..., :3] = N
                for i, q in enumerate(kl):
                    a[i // rz * h:i // rz * h + h, i % rz * w:i % rz * w + w] = q.repeat(P, 0).repeat(P, 1)
            else:
                a, rz = o.repeat(P, 0).repeat(P, 1), None
            el.append((n, a, rz))
        el.sort(key=lambda q: (-max(q[1].shape[0], q[1].shape[1]) * 4 - min(q[1].shape[:2]), q[0]))
        wolne = [[(0, 0, B + 4, B + 4)]]  # na każdym arkuszu: wolne prostokąty x, y, szerokość, wysokość (z zapasem na odstęp przy brzegu)
        for n, a, rz in el:
            h, w = g4(a.shape[0]) + 4, g4(a.shape[1]) + 4
            naj = None
            for i, f in enumerate(wolne + [[(0, 0, B + 4, B + 4)]]):
                for x, y, fw, fh in f:
                    if fw >= w and fh >= h and (naj is None or (i, min(fw - w, fh - h), y, x) < naj):
                        naj = (i, min(fw - w, fh - h), y, x)
            i, _, y, x = naj
            if i == len(wolne):
                wolne.append([(0, 0, B + 4, B + 4)])
            nowe = []
            for fx, fy, fw, fh in wolne[i]:
                if x >= fx + fw or x + w <= fx or y >= fy + fh or y + h <= fy:
                    nowe.append((fx, fy, fw, fh))
                    continue
                nowe += [q for q in ((fx, fy, x - fx, fh), (x + w, fy, fx + fw - x - w, fh), (fx, fy, fw, y - fy), (fx, y + h, fw, fy + fh - y - h)) if q[2] > 4 and q[3] > 4]
            wolne[i] = [q for q in set(nowe) if not any(q != r and q[0] >= r[0] and q[1] >= r[1] and q[0] + q[2] <= r[0] + r[2] and q[1] + q[3] <= r[1] + r[3] for r in nowe)]
            wynik[n] = (nr + i, x, y, a, rz)
        nr += len(wolne)
    return wynik, nr


def zapisz(s):
    miejsca, ile = uloz(s)
    pl = [np.zeros((1024, 1024, 4), np.uint8) for _ in range(ile)]
    for p in pl:
        p[..., :3] = N
    for n, (i, x, y, a, _) in miejsca.items():
        h, w = a.shape[:2]
        t = a.copy()
        t[t[..., 3] == 0, :3] = N if not s[n][4].get("gladkie") else t[t[..., 3] == 0, :3]
        pl[i][y:y + h, x:x + w] = t
    for f in os.listdir(OUT):
        if re.match(NAZWA + r"\d+\.png$", f):
            os.remove(os.path.join(OUT, f))
    rejestr = json.load(open(os.path.join(C11, "assets", "manifest.json"), encoding="utf-8"))["assets"]
    lin = ["-- Obrazki sklepu za Robux, część druga: paczki, nagroda za grupę, kręcące się ikony, ruchome banery. Pisze narzedzia/mix/ui_sklep2.py; ręcznie nie poprawiać.",
           "-- czesci: { obraz, x, y, szerokość, wysokość, ile jednostek ekranu ma piksel pliku }; film: wymiary jednej klatki, następne w prawo po wRzedzie, potem niżej; gladkie: bez siatki pikseli", "return {", "\tobrazy = {"]
    for i, p in enumerate(pl):
        n = NAZWA + str(i + 1)
        yy = np.where((p[..., 3] > 0).any(1))[0][-1] + 1
        plik = os.path.join(OUT, n + ".png")
        Image.fromarray(p[:next(v for v in (256, 512, 1024) if v >= yy)]).save(plik, optimize=True)
        r = rejestr.get(n, {})  # wgrany i od tej pory niezmieniony zostaje przy swoim numerze
        ten = hashlib.sha256(open(plik, "rb").read()).hexdigest() == r.get("approved_sha256")
        lin.append('\t\t"rbxassetid://%s",' % (r["roblox_image"] if ten and r.get("roblox_image") else n))
        print(n, "%d × %d, zajęte %.0f%%" % (1024, next(v for v in (256, 512, 1024) if v >= yy), 100 * (p[:yy, :, 3] > 0).mean()))
    lin += ["\t},", "\tczesci = {"]
    for n, (gr, o, P, jed, k) in s.items():
        i, x, y, a, rz = miejsca[n]
        w, h, dod = a.shape[1], a.shape[0], ""
        if "film" in k:
            ile_, fps = k["film"][1:]
            w, h = w // rz, h // -(-ile_ // rz)
            dod = ", klatek = %d, wRzedzie = %d, fps = %d" % (ile_, rz, fps)
        if k.get("gladkie"):
            dod += ", gladkie = true"
        lin.append("\t\t%s = { %d, %d, %d, %d, %d, %g%s }," % (n, i + 1, x, y, w, h, jed, dod))
    lin += ["\t},", "}", ""]
    open(os.path.join(WSP, "AtlasSklep2.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(lin))
    print("atlasy: %d, części: %d" % (len(pl), len(s)))


def plansza(s, plik):
    """wszystkie części w wielkości z ekranu (× 2)"""
    t = Image.new("RGB", (1900, 6000), (74, 92, 132))
    x = y = 8
    h = 0
    for n, (_, o, P, jed, k) in s.items():
        if "film" in k:
            o = klatki(o, k["film"])[0]
        im = Image.fromarray(o).resize((round(o.shape[1] * P * jed * 2), round(o.shape[0] * P * jed * 2)), 0)
        if x + im.width > 1890:
            x, y, h = 8, y + h + 8, 0
        t.paste(im, (x, y), im)
        x, h = x + im.width + 8, max(h, im.height)
    t.crop((0, 0, 1900, y + h + 8)).save(plik)


if __name__ == "__main__":
    czs = czesci()
    zapisz(czs)
    if "--plansza" in sys.argv:
        plansza(czs, sys.argv[sys.argv.index("--plansza") + 1])
