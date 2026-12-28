# -*- coding: utf-8 -*-
"""Produkty i przepustki do Creator Hub: nazwy, opisy i ceny z zrodla/wspolne/Oferta.luau oraz ikony 512 × 512 z rysunków sklepu.

python -B narzedzia/produkty.py                  # lista: co trzeba założyć, za ile, co już ma numer; niczego nie zakłada
python -B narzedzia/produkty.py ikony            # assets/processed/Crycket11/produkty/<id>.png i plansza do obejrzenia: robocze/produkty/plansza.png
python -B narzedzia/produkty.py wpisz <plik>     # numery z Creator Hub do Oferta.luau; plik JSON: {"kula1": 123, "sila2": 456, …}

Samo zakładanie: Open Cloud przez okno Crycket11 (POST …/developer-products i …/game-passes, multipart, imageFile), po osobnej zgodzie Pawła, bo produktu nie da się skasować.
Zawsze isManagedPricingEnabled=false (ceny są takie, jakie zatwierdził Paweł) i isTrialEnabled=false (gra nie obsługuje przepustek na próbę).
Niczego nie oznaczać w Creator Hub jako „Listed”: sprzedaż poza grą omija nasze sprawdzenie kraju przy losowaniach (Sejf/Gra/Sklep za Robux.md).
Ikona: wszystko, co ważne, mieści się w kole, bo Roblox przycina rogi."""
import json, math, os, re, sys
from PIL import Image, ImageDraw, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(TU)
OFERTA = os.path.join(C11, "zrodla", "wspolne", "Oferta.luau")
OBR = os.path.join(C11, "assets", "processed", "Crycket11")
IKONY = os.path.join(OBR, "produkty")
MINUTY = {60: "1 hour", 480: "8 hours", 1440: "1 day", 2880: "2 days"}
MIDAS = "A premium strike that is yours forever. Whatever the golden paw touches turns to gold. As lucky as your best strike and 1.5x the power of your strongest one, so it grows with you."
sys.stdout.reconfigure(encoding="utf-8")


def oferta():
    """Wpisy w kolejności z pliku: dict(id, nazwa, opis, robux, nr, rodzaj)."""
    t = open(OFERTA, encoding="utf-8").read()
    pety = [(n, float(p)) for n, p in re.findall(r'nazwa = "([^"]+)", rzadkosc = "\w+", procent = ([\d.]+)', t)]
    assert len(pety) == 6 and abs(sum(p for _, p in pety) - 100) < 1e-9, "Oferta: szanse z kuli"
    szanse = ", ".join("%s %g%%" % x for x in pety)
    w = []
    for l in t.split("\n"):
        m = re.match(r'\s*\{ id = "(\w+)".*\brobux = (\d+).*\b(produkt|przepustka) = (\d+)', l)
        if not m:
            continue
        pola = {k: a or b for k, a, b in re.findall(r'\b(\w+) = (?:"([^"]*)"|([\d.]+))', l)}
        x = dict(id=m[1], robux=int(m[2]), rodzaj=m[3], nr=int(m[4]))
        ile, nazwa, opis, minuty, co = (pola.get(k) for k in ("ile", "nazwa", "opis", "minuty", "co"))
        if ile:
            x.update(nazwa="Royal Orb x%s" % ile, opis="Opens %s Royal Orb%s with exclusive pets. Chances for each orb: %s." % (ile, "" if ile == "1" else "s", szanse))
        elif co == "sila":
            x.update(nazwa=nazwa.title(), opis="Kick power worth %s of training. The shop shows the exact number before you buy." % MINUTY[int(minuty)])
        elif co == "monety":
            x.update(nazwa=nazwa.title(), opis="Paws worth %s of your pets' earnings, at least %s. The shop shows the exact number before you buy." % (MINUTY[int(minuty)], format(int(pola["podloga"]), ",")))
        else:
            x.update(nazwa=nazwa.title() if x["id"] == "midas" else re.sub(r"^2X (.*)$", lambda q: "2x " + q[1].title(), nazwa), opis=MIDAS if x["id"] == "midas" else opis)
        w.append(x)
    assert len(w) == 14 and len({x["id"] for x in w}) == 14, "Oferta: %d wpisów zamiast 14" % len(w)
    return w


# ---- ikony: 64 × 64 piksele rysunku, każdy po 8 pikseli pliku ----
N, SK = 64, 8
TLA = dict(kula=((52, 24, 112), (86, 44, 168), (255, 205, 82)), moc=((150, 42, 28), (206, 74, 36), (255, 214, 92)), lapki=((14, 92, 96), (24, 136, 130), (255, 224, 110)),
           sila2=((146, 34, 52), (200, 58, 66), (255, 222, 120)), monety2=((150, 88, 16), (206, 134, 28), (255, 240, 160)), szczescie2=((18, 98, 50), (34, 144, 72), (232, 255, 150)), szybkosc2=((20, 66, 150), (34, 108, 206), (190, 240, 255)), midas=((38, 26, 12), (74, 50, 16), (255, 210, 84)))


def czesc(nazwa):
    """Kawałek atlasu sklepu w pikselach rysunku (w pliku jeden piksel rysunku to 4 × 4)."""
    for plik, wzor in (("AtlasSklep.luau", "C11UISklep%d.png"), ("AtlasSklep2.luau", "C11UISklepB%d.png")):
        m = re.search(r"^\t\t%s = \{ (\d+), (\d+), (\d+), (\d+), (\d+)," % nazwa, open(os.path.join(C11, "zrodla", "wspolne", plik), encoding="utf-8").read(), re.M)
        if m:
            nr, x, y, s, w = map(int, m.groups())
            return Image.open(os.path.join(OBR, wzor % nr)).convert("RGBA").crop((x, y, x + s, y + w))
    raise SystemExit("brak w atlasie: " + nazwa)


def male(im, ile=4):
    return im.resize((max(1, round(im.width / ile)), max(1, round(im.height / ile))), Image.NEAREST)


def napis(t, kolor, skala=1, kontur=(24, 14, 40)):
    f = ImageFont.truetype(os.path.join(TU, "podglad", "czcionki", "Silkscreen-Bold.ttf"), 8)
    x0, y0, x1, y1 = f.getbbox(t)
    m = Image.new("L", (x1 - x0, y1 - y0)); d = ImageDraw.Draw(m); d.fontmode = "1"; d.text((-x0, -y0), t, 255, font=f)
    m = m.crop(m.getbbox()); m = m.resize((m.width * skala, m.height * skala), Image.NEAREST)
    im = Image.new("RGBA", (m.width + 2, m.height + 3))
    for dx in range(3):
        for dy in range(4): im.paste(kontur + (255,), (dx, dy), m)  # kontur na piksel, w dół na dwa
    im.paste(kolor + (255,), (1, 1), m)
    return im


def tlo(rodzaj):
    a, b, c = TLA[rodzaj]
    im = Image.new("RGBA", (N, N)); p = im.load()
    for y in range(N):
        for x in range(N):
            dx, dy = x + 0.5 - N / 2, y + 0.5 - N / 2; r = math.hypot(dx, dy)
            k = b if int((math.atan2(dy, dx) / (2 * math.pi) + 1) * 24 + 0.5) % 2 else a
            j = 1.28 if r < 13 else 1.14 if r < 20 else 1.0 if r < 27 else 0.84  # jaśniej za przedmiotem, ciemniej przy brzegu; kręgi, a nie gładkie przejście
            p[x, y] = tuple(min(255, round(v * j)) for v in k) + (255,)
            if 28.9 <= r < 30.9: p[x, y] = tuple(round(v * (1.0 if dy < 4 else 0.78)) for v in c) + (255,)  # złoty pierścień w granicach koła, które zostawia Roblox
            elif 30.9 <= r < 31.9 or 27.9 <= r < 28.9: p[x, y] = tuple(round(v * 0.45) for v in a) + (255,)
    return im


def ikona(x):
    i = x["id"]; rodzaj = re.sub(r"\d+$", "", i) if i[:-1] in ("moc", "lapki") or i.startswith("kula") else i
    im = tlo(rodzaj)

    def klej(o, sx, sy): im.alpha_composite(o, (round(sx - o.width / 2), round(sy - o.height / 2)))
    if rodzaj == "kula":
        k = male(czesc("kula_s"))
        if i == "kula1": klej(k, 32, 30)
        else:
            m = male(czesc("kula_m"))
            for dx, dy in (((-13, -3), (13, -3)) if i == "kula5" else ((-15, 0), (15, 0), (-9, -12), (9, -12))): klej(m, 32 + dx, 30 + dy)
            klej(k, 32, 31)
        klej(napis("x" + re.sub(r"\D", "", i), (255, 226, 96), 2), 32, 51)
    elif rodzaj in ("moc", "lapki"): klej(male(czesc(i)), 32, 32)
    elif rodzaj == "midas":
        l = czesc("b_midas_lapa"); l = l.crop(l.getchannel("A").point(lambda v: 255 if v > 150 else 0).getbbox()); q = 47 * SK / max(l.size); l = l.resize((round(l.width * q), round(l.height * q)), Image.LANCZOS)
        im = im.resize((N * SK, N * SK), Image.NEAREST); im.alpha_composite(l, ((im.width - l.width) // 2, (im.height - l.height) // 2)); return im.convert("RGB")
    else:
        klej(male(czesc("i_" + i)), 32, 25); klej(napis("2X", (255, 240, 170), 2), 32, 47)
    return im.resize((N * SK, N * SK), Image.NEAREST).convert("RGB")


def ikony():
    os.makedirs(IKONY, exist_ok=True); rob = os.path.join(C11, "robocze", "produkty"); os.makedirs(rob, exist_ok=True)
    w = oferta(); pl = Image.new("RGB", (7 * 220 + 20, 2 * 270 + 20), (28, 26, 36)); d = ImageDraw.Draw(pl); f = ImageFont.truetype(os.path.join(TU, "podglad", "czcionki", "Silkscreen-Regular.ttf"), 16)
    kolo = Image.new("L", (800, 800)); ImageDraw.Draw(kolo).ellipse((0, 0, 799, 799), fill=255); kolo = kolo.resize((200, 200), Image.LANCZOS)
    for k, x in enumerate(w):
        im = ikona(x); assert im.size == (512, 512); im.save(os.path.join(IKONY, x["id"] + ".png"), optimize=True)
        px, py = 20 + (k % 7) * 220, 20 + (k // 7) * 270; pl.paste(im.resize((200, 200), Image.LANCZOS), (px, py), kolo)  # w kole, tak jak pokaże Roblox
        d.text((px, py + 206), x["nazwa"], (255, 255, 255), font=f); d.text((px, py + 226), "%d R$" % x["robux"], (120, 230, 120), font=f)
    pl.save(os.path.join(rob, "plansza.png")); print("14 ikon:", IKONY, "\nplansza:", os.path.join(rob, "plansza.png"))


def lista():
    w = oferta()
    for x in w:
        assert len(x["nazwa"]) <= 50 and len(x["opis"]) <= 1000, x["id"]
        print("%-11s %-10s %4d R$  %-17s %s%s" % (x["id"], x["rodzaj"], x["robux"], x["nazwa"], x["opis"], "  [numer %d]" % x["nr"] if x["nr"] else ""))
    print("do założenia: %d produktów, %d przepustek" % tuple(sum(1 for x in w if x["rodzaj"] == r and not x["nr"]) for r in ("produkt", "przepustka")))


def wpisz(plik):
    nry = json.load(open(plik, encoding="utf-8")); t = open(OFERTA, encoding="utf-8", newline="").read(); znane = {x["id"]: x for x in oferta()}
    assert len(set(nry.values())) == len(nry), "dwa razy ten sam numer"
    for i, nr in nry.items():
        assert i in znane and isinstance(nr, int) and nr > 0, (i, nr)
        t, ile = re.subn(r'(\{ id = "%s".*\b%s = )\d+' % (i, znane[i]["rodzaj"]), lambda m: m[1] + str(nr), t); assert ile == 1, i
    open(OFERTA, "w", encoding="utf-8", newline="").write(t); print("wpisane:", len(nry)); lista()


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a: lista()
    elif a[0] == "ikony": ikony()
    elif a[0] == "wpisz" and len(a) == 2: wpisz(a[1])
    else: raise SystemExit(__doc__)
