#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Podgląd ekranu gry (interfejs) bez Studio: uruchamia prawdziwe moduły Interfejs/* na namiastce GUI (gui.luau) i rysuje je z wgranych obrazów.
PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py <scena.luau> <folder poza repo> [--plansza kolumny] [--tlo obraz.jpg] [--lupa n]
Scena to kod Luau: ma `Interfejs`, `Katalog`, `Wzory`, `ekran(szer, wys, dotyk)`, `klatki(ile)` i `zdjecie("nazwa")`; przykład: ekran_scena.luau obok.
Przykłady: ekran_rozmiary.luau (HUD i plecak na trzech ekranach), ekran_pasek.luau (pasek poziomu z bliska: --lupa 3). --lupa: obrazy n razy większe niż ekran.
Rysuje jak Roblox: Pixelated bez wygładzania, czcionka z pliku, obrazek jeszcze niewgrany („rbxassetid://C11Nazwa”) z assets/processed po nazwie.
Pokazuje układ, nachodzenie i czytelność. Nie pokazuje ruchu przycisków, świata 3D ani prawdziwych czcionek zastępczych Robloxa."""
import glob, json, os, re, subprocess, sys
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from functools import lru_cache
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau  # noqa: E402
C11 = os.path.dirname(os.path.dirname(TU))
ZR = os.path.join(C11, "zrodla")
OBR = os.path.join(C11, "assets", "processed", "Crycket11")
S = 2  # rysowanie w podwójnej wielkości (telefon ma kilka pikseli na punkt); komputer 1:1
FONT = {False: os.path.join(TU, "czcionki", "Silkscreen-Regular.ttf"), True: os.path.join(TU, "czcionki", "Silkscreen-Bold.ttf")}
ZAST = r"C:\Windows\Fonts\seguisym.ttf"
EMOJI = (sorted(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\fonts\RobloxEmoji.ttf"))) or [None])[-1]  # znak Robuxów (U+E002) silnik bierze z tej czcionki; bez Robloxa na dysku zostaje kwadracik


def tekst(p):
    return open(p, encoding="utf-8").read()


def wklej(kod):
    kod = re.sub(r"^--@plik (\S+)$", lambda m: tekst(os.path.join(C11, m[1])), kod, flags=re.M)  # scena może wkleić skrypt gry (ekran ładowania)

    def kawalek(m):  # --@kawalek plik|od|do: prawdziwy kod od wiersza, który zaczyna się tak, do wiersza, który zaczyna się tak (bez niego)
        s = tekst(os.path.join(C11, m[1]))
        a = s.index("\n" + m[2]) + 1
        return s[a:s.index("\n" + m[3], a) + 1]
    return re.sub(r"^\s*--@kawalek ([^|\n]+)\|([^|\n]+)\|([^|\n]+)$", kawalek, kod, flags=re.M)


def sklej(scena):
    rbx = tekst(os.path.join(TU, "rbx.luau"))
    out = [rbx[:rbx.index("---------------------------------------------------------------- siatki")], tekst(os.path.join(TU, "gui.luau")),
           'local CR = Instance.new("Folder", RS) CR.Name = "Crycket" local INT = nil']
    w = os.path.join(ZR, "wspolne")
    for n in ("Katalog", "Oferta", "Wzory", "Liczby", "Skille", "Atlas", "Grafiki", "AtlasSklep", "AtlasSklep2"):
        out.append('modul(CR, "%s", function(script)\n%s\nend)' % (n, tekst(os.path.join(w, n + ".luau"))))
    k = os.path.join(ZR, "klient", "Interfejs")
    out.append('INT = modul(nil, "Interfejs", function(script)\n%s\nend)' % tekst(os.path.join(k, "init.luau")))
    for f in sorted(os.listdir(k)):
        if f != "init.luau":
            out.append('modul(INT, "%s", function(script)\n%s\nend)' % (f[:-5], tekst(os.path.join(k, f))))
    out.append('local SAM = modul(nil, "Samouczek", function(script)\n%s\nend)' % tekst(os.path.join(ZR, "klient", "Samouczek.luau")))
    out.append('''local Interfejs, Katalog, Wzory = require(INT), require(CR.Katalog), require(CR.Wzory)
local function ekran(szer, wys, dotyk, pad)
	EKRAN.w, EKRAN.h = szer, wys
	EKRAN.bok, EKRAN.dol = if szer == 844 then 47 else 0, if szer == 844 then 21 else 0 -- 844 × 390: telefon z wcięciem
	UIS.PreferredInput = if pad then "PreferredInput.Gamepad" elseif dotyk then "PreferredInput.Touch" else "PreferredInput.KeyboardAndMouse"
	kamera.ViewportSize = Vector2.new(szer, wys)
end
local function klatki(ile) for _ = 1, ile or 60 do czas(1 / 60) Interfejs.klatka(T, 1 / 60) end end
local function zdjecie(nazwa) zrzut(nazwa, { PG:FindFirstChild("Kino"), PG:FindFirstChild("Swiat"), PG:FindFirstChild("Crycket11"), PG:FindFirstChild("Strzalka") }) end''')
    out.append(wklej(tekst(scena)))
    return "\n".join(out)


REJESTR = {str(v["roblox_image"]): v["processed"] for v in json.loads(tekst(os.path.join(C11, "assets", "manifest.json")))["assets"].values() if v.get("roblox_image") and v.get("processed")}


@lru_cache(None)
def obraz(ident):  # numer z rejestru albo sama nazwa pliku
    n = ident.replace("rbxassetid://", "")
    p = os.path.join(C11, REJESTR[n]) if n in REJESTR else os.path.join(OBR, n + ".png")
    if os.path.exists(p):
        return Image.open(p).convert("RGBA")
    print("BRAK OBRAZKA", ident)
    return None


@lru_cache(None)
def font(px, zast="", gr=False):  # zast: znak, którego Silkscreen nie ma
    return ImageFont.truetype((EMOJI if zast == "\ue002" and EMOJI else ZAST) if zast else FONT[gr], px)


@lru_cache(None)
def ma_znak(z):
    f = font(40)
    return z == " " or f.getmask(z).getbbox() is not None and bytes(f.getmask(z)) != bytes(f.getmask("\uffff"))


EM = sum(font(1000).getmetrics()) / 1000  # wielkość tekstu w Robloxie to wysokość wiersza


def szer(t, px, gr=False):
    return sum(font(px, "" if ma_znak(c) else c, gr).getlength(c) for c in t) if not all(map(ma_znak, t)) else font(px, "", gr).getlength(t)


def lam(t, px, w, gr=False):
    wiersze, b = [], ""
    for s in t.split(" "):
        n = (b + " " + s) if b else s
        if b and szer(n, px, gr) > w:
            wiersze.append(b)
            b = s
        else:
            b = n
    return wiersze + [b]


def przejscie(gr, W, H, ox, oy, w, h):
    """UIGradient na płótnie W × H, na którym element w × h zaczyna się w (ox, oy): mnożnik barwy i krycia każdego piksela. Idzie przez środek elementu, od krawędzi do krawędzi (jak w Robloxie)."""
    si, co = np.sin(np.radians(gr["rot"])), np.cos(np.radians(gr["rot"]))
    dl = min(w / max(1e-6, abs(co)), h / max(1e-6, abs(si)))
    yy, xx = np.mgrid[0:H, 0:W]
    pw, ph = gr.get("off") or (0, 0)  # przesunięcie jako część szerokości i wysokości elementu; poza przejściem trwają wartości z końców (Clamp)
    tt = ((xx + 0.5 - ox - w * (0.5 + pw)) * co + (yy + 0.5 - oy - h * (0.5 + ph)) * si) / max(1, dl) + 0.5
    kol = np.dstack([np.interp(tt, [q[0] for q in gr["c"]], [q[1][i] for q in gr["c"]]) for i in range(3)]) if gr["c"] else np.ones((H, W, 3))
    return kol, np.interp(tt, [q[0] for q in gr["a"]], [1 - q[1] for q in gr["a"]])


def zgradientem(im, gr, ox, oy, w, h):
    kol, kr = przejscie(gr, im.width, im.height, ox, oy, w, h)
    return Image.fromarray((np.asarray(im.convert("RGBA")) * np.dstack([kol, kr])).round().clip(0, 255).astype(np.uint8), "RGBA")


def napis(plotno, n, x, y, w, h, sk):
    t = n["t"]
    h, gr = h * (1 - n.get("pd", 0)), t["gr"]
    if w < 2 or h < 2:
        return
    kolory, czysty = [], ""  # RichText: tylko <font color="#…">
    for q in re.split(r'(<font color="#\w{6}">.*?</font>)', t["t"]) if t.get("rt") else [t["t"]]:
        m = re.fullmatch(r'<font color="#(\w{6})">(.*?)</font>', q)
        q, k = (m[2], tuple(bytes.fromhex(m[1]))) if m else (q, tuple(round(v * 255) for v in t["c"]))
        czysty += q
        kolory += [k] * len(q)
    t = dict(t, t=czysty)
    rozm = int(min(100 * S, h)) if t["sk"] else int(t["ts"] * sk)
    while rozm > 4:
        px = max(4, round(rozm / EM))
        wi = lam(t["t"], px, w, gr)
        if not t["sk"] or (len(wi) * rozm <= h + 0.5 and max(szer(a, px, gr) for a in wi) <= w):
            break
        rozm -= 1
    ob = n.get("ob")
    g = round(ob["g"] * sk) if ob and not ob["ramka"] else 0
    lay = Image.new("RGBA", (int(w + 4 * g + 8), int(len(wi) * rozm + 4 * g + 8)), (0, 0, 0, 0))
    maska, mob = Image.new("L", lay.size), Image.new("L", lay.size)
    d, do = ImageDraw.Draw(maska), ImageDraw.Draw(mob)
    asc = font(px, "", gr).getmetrics()[0]
    for i, a in enumerate(wi):
        dl = szer(a, px, gr)
        xx = 2 * g + 4 + {"Left": 0, "Right": w - dl}.get(t["x"], (w - dl) / 2)
        yy = 2 * g + 4 + i * rozm
        for c in ([a] if all(map(ma_znak, a)) else a):
            f = font(px, c if len(c) == 1 and not ma_znak(c) else "", gr)
            pol = (xx, yy + asc)
            d.text(pol, c, font=f, fill=255, anchor="ls")
            if g and not ob.get("miter"):
                do.text(pol, c, font=f, fill=255, anchor="ls", stroke_width=g)
            xx += f.getlength(c)
    if g:
        if ob.get("miter"):  # kwadratowe rogi obrysu
            mob = maska.filter(ImageFilter.MaxFilter(2 * g + 1))
        lay.paste(tuple(round(q * 255) for q in ob["c"]) + (255,), (0, 0), mob.point(lambda v: round(v * (1 - ob["a"]))))
    kol = Image.new("RGBA", lay.size, tuple(round(q * 255) for q in t["c"]) + (0,))
    if len(set(kolory)) > 1 and len(wi) == 1:
        x0 = 2 * g + 4 + {"Left": 0, "Right": w - szer(czysty, px, gr)}.get(t["x"], (w - szer(czysty, px, gr)) / 2)
        for i, k in enumerate(kolory):
            kol.paste(k + (0,), (round(x0 + szer(czysty[:i], px, gr)), 0, round(x0 + szer(czysty[:i + 1], px, gr)), lay.height))
    kol.putalpha(maska.point(lambda v: round(v * (1 - t["a"]))))
    if n.get("gr"):
        kol = zgradientem(kol, n["gr"], 2 * g + 4, 2 * g + 4 - (h - len(wi) * rozm) / 2, w, h)
    lay.alpha_composite(kol)
    naloz(plotno, lay, x - 2 * g - 4, y + (h - len(wi) * rozm) / 2 - 2 * g - 4)


def naloz(plotno, im, x, y):
    x, y = round(x), round(y)
    a, b, c, d = max(0, x), max(0, y), min(plotno.width, x + im.width), min(plotno.height, y + im.height)
    if c > a and d > b:
        plotno.alpha_composite(im.crop((a - x, b - y, c - x, d - y)), (a, b))


def zmniejsz(im, w, h, px=False):
    w, h = max(1, round(w)), max(1, round(h))
    if px:
        return im.resize((w, h), Image.NEAREST)
    return im.convert("RGBa").resize((w, h), Image.LANCZOS if w < im.width else Image.BICUBIC).convert("RGBA")


@lru_cache(4000)
def grafika(o, r, typ, ss, sc, w, h, c, a, pix):
    im = obraz(o)
    if im is None:
        im = Image.new("RGBA", (64, 64), (255, 0, 255, 255))
        r = (0, 0, 0, 0)
    if r[2] > 0:
        im = im.crop((int(r[0]), int(r[1]), int(r[0] + r[2]), int(r[1] + r[3])))
    if typ == "Slice" and sc:
        wy = Image.new("RGBA", (max(1, round(w)), max(1, round(h))))
        l, g, p, d = sc[0] * ss, sc[1] * ss, (im.width - sc[2]) * ss, (im.height - sc[3]) * ss
        f = min(1, w / max(1, l + p), h / max(1, g + d))
        l, g, p, d = l * f, g * f, p * f, d * f
        xs, ys = [0, l, wy.width - p, wy.width], [0, g, wy.height - d, wy.height]
        zx, zy = [0, sc[0], sc[2], im.width], [0, sc[1], sc[3], im.height]
        xs, ys = [round(v) for v in xs], [round(v) for v in ys]
        for i in range(3):
            for j in range(3):
                if xs[i + 1] > xs[i] and ys[j + 1] > ys[j] and zx[i + 1] > zx[i] and zy[j + 1] > zy[j]:
                    wy.paste(zmniejsz(im.crop((int(zx[i]), int(zy[j]), int(zx[i + 1]), int(zy[j + 1]))), xs[i + 1] - xs[i], ys[j + 1] - ys[j], pix), (xs[i], ys[j]))
        im = wy
    elif typ == "Fit":
        f = min(w / im.width, h / im.height)
        im = zmniejsz(im, im.width * f, im.height * f, pix)
    else:
        im = zmniejsz(im, w, h, pix)
    if c != (1, 1, 1) or a > 0:
        q = np.asarray(im).astype(np.float32) * np.array([c[0], c[1], c[2], 1 - a], np.float32)
        im = Image.fromarray(q.round().clip(0, 255).astype(np.uint8), "RGBA")
    return im


def tlo(plotno, n, x, y, w, h, sk):
    r = n.get("rog")
    if w > 4000 and not (r or n.get("gr") or n.get("ob")):  # przyciemnienie za oknem wystaje daleko poza ekran: wystarczy to, co widać
        x2, y2 = min(x + w, plotno.width), min(y + h, plotno.height)
        x, y = max(0, x), max(0, y)
        w, h = x2 - x, y2 - y
    pr = min(w, h) * r[0] + r[1] * sk if r else 0
    pr = min(pr, w / 2, h / 2)
    ob = n.get("ob")
    g = ob["g"] * sk if ob and (ob["ramka"] or not n["k"].startswith("Text")) else 0
    m = int(g + 2)
    W, H = int(w) + 2 * m, int(h) + 2 * m
    if W < 1 or H < 1 or W > 6000 or H > 6000:
        W, H = min(W, 6000), min(H, 6000)
    if g:
        l = Image.new("L", (W, H))
        d = ImageDraw.Draw(l)
        d.rounded_rectangle([m - g, m - g, m + w + g, m + h + g], 0 if ob.get("miter") and not pr else pr + g, fill=255)
        if n["bt"] > 0:
            d.rounded_rectangle([m, m, m + w, m + h], pr, fill=0)
        k = Image.new("RGBA", (W, H), tuple(round(q * 255) for q in ob["c"]) + (0,))
        k.putalpha(l.point(lambda v: round(v * (1 - ob["a"]))))
        naloz(plotno, k, x - m, y - m)
    if n["bt"] < 1 and w >= 1 and h >= 1:  # mniejszego niż piksel nie widać
        l = Image.new("L", (W, H))
        ImageDraw.Draw(l).rounded_rectangle([m, m, m + w - 1, m + h - 1], pr, fill=round(255 * (1 - n["bt"])))
        k = Image.new("RGBA", (W, H), tuple(round(q * 255) for q in n["bc"]) + (0,))
        gr = n.get("gr")
        if gr:
            kol, kr = przejscie(gr, W, H, m, m, w, h)
            l = Image.fromarray((np.asarray(l) * kr).astype(np.uint8), "L")
            k = Image.fromarray(np.dstack([kol * np.array(n["bc"]) * 255, np.zeros((H, W))]).round().clip(0, 255).astype(np.uint8), "RGBA")
        k.putalpha(l)
        naloz(plotno, k, x - m, y - m)


def rysuj(plotno, n, dx=0, dy=0):
    x, y, w, h = [q * S for q in n["r"]]
    x, y, sk = x - dx, y - dy, n["s"] * S
    if n["k"] != "ScreenGui" and abs(n["rot"]) > 0.05:  # obrót całego poddrzewa wokół środka
        b = int(3 * max(w, h) + 80)  # z zapasem na to, co wystaje poza rodzica
        l = Image.new("RGBA", (b, b), (0, 0, 0, 0))
        rot, n = n["rot"], dict(n, rot=0)
        cx, cy = x + w / 2, y + h / 2
        rysuj(l, n, n["r"][0] * S - (b - w) / 2, n["r"][1] * S - (b - h) / 2)
        return naloz(plotno, l.rotate(-rot, Image.BICUBIC), cx - b / 2, cy - b / 2)
    dz = sorted(n["d"], key=lambda q: q["z"])
    cel, x0, y0 = plotno, 0, 0
    if n["k"] != "ScreenGui":
        for q in dz:
            if q["z"] < 0:
                rysuj(cel, q, dx, dy)
        tlo(plotno, n, x, y, w, h, sk)
        i = n.get("i")
        if i and w >= 1 and h >= 1:
            sc = i.get("sc")
            im = grafika(i["o"], tuple(i["r"]), i["typ"], i["ss"] * sk, tuple(sc) if sc else None, round(w), round(h), tuple(i["c"]), i["a"], i["px"])
            if n.get("gr"):
                im = zgradientem(im, n["gr"], (im.width - w) / 2, (im.height - h) / 2, w, h)
            naloz(plotno, im, x + (w - im.width) / 2, y + (h - im.height) / 2)
        if n.get("t"):
            napis(plotno, n, x, y, w, h, sk)
        if n["clip"]:
            if w < 1 or h < 1:
                return
            x0, y0 = round(x), round(y)
            cel = Image.new("RGBA", (round(w), round(h)), (0, 0, 0, 0))
    for q in dz:
        if q["z"] >= 0 or n["k"] == "ScreenGui":
            rysuj(cel, q, dx + x0, dy + y0)
    if cel is not plotno:
        naloz(plotno, cel, x0, y0)
        b = n.get("bar")
        if b and b[1] * S > h + 1:
            u = h / (b[1] * S)
            g = b[2] * S * n["s"]
            ImageDraw.Draw(plotno).rounded_rectangle([x + w - g, y + b[0] * S * u, x + w, y + b[0] * S * u + h * u], 0, fill=(255, 204, 40, 255))


def tlo_gry(w, h, plik=None):
    if plik:
        im = Image.open(plik).convert("RGB")
        f = max(w / im.width, h / im.height)
        im = im.resize((round(im.width * f), round(im.height * f)))
        return im.crop(((im.width - w) // 2, (im.height - h) // 2, (im.width - w) // 2 + w, (im.height - h) // 2 + h)).convert("RGBA")
    a = np.zeros((h, w, 3), np.uint8)
    g = int(h * 0.42)
    a[:g] = np.linspace([120, 196, 255], [206, 236, 255], g)[:, None]
    a[g:] = np.linspace([150, 222, 110], [96, 190, 74], h - g)[:, None]
    p = (np.arange(h - g)[:, None] // max(1, h // 14)) % 2 == 0
    a[g:] = np.where(p[..., None], a[g:] * 0.93, a[g:])
    return Image.fromarray(a).convert("RGBA")


def main():
    global S
    a = sys.argv[1:]
    op = {"--plansza": "2", "--tlo": None, "--lupa": "1"}
    for k in list(op):
        if k in a:
            i = a.index(k)
            op[k] = a[i + 1]
            del a[i:i + 2]
    scena, out, lupa = a[0], a[1], int(op["--lupa"])
    os.makedirs(out, exist_ok=True)
    kod = os.path.join(out, "ekran_kod.luau")
    open(kod, "w", encoding="utf-8").write(sklej(scena))
    r = subprocess.run([luau(), kod], capture_output=True, text=True, encoding="utf-8", timeout=300)  # zwykle 10–25 s, ale obok innych prac kilka razy dłużej
    if r.stderr or r.returncode:
        print("BŁĄD:", (r.stderr or r.stdout)[-1500:])
    zdj = []
    for l in r.stdout.splitlines():
        if not l.startswith("Z|"):
            print(l)
            continue
        _, nazwa, w, h, j = l.split("|", 4)
        w, h = int(w), int(h)
        S = lupa * (2 if w < 1600 else 1)
        im = tlo_gry(w * S, h * S, op["--tlo"])
        for k in json.loads(j):
            rysuj(im, k)
        w, h = w * lupa, h * lupa
        im = im.convert("RGB").resize((w, h), Image.LANCZOS)
        ImageDraw.Draw(im).text((w // 2 - 60, h - 12), nazwa, fill=(255, 0, 0))
        im.save(os.path.join(out, nazwa + ".png"))
        zdj.append(im)
    if zdj:
        kol = int(op["--plansza"])
        W, H = max(i.width for i in zdj), max(i.height for i in zdj)
        pl = Image.new("RGB", (kol * (W + 6), -(-len(zdj) // kol) * (H + 6)), (255, 255, 255))
        for i, im in enumerate(zdj):
            pl.paste(im, (i % kol * (W + 6), i // kol * (H + 6)))
        pl.save(os.path.join(out, "plansza.jpg"), quality=90)
        print("plansza: %d zdjęć, %s" % (len(zdj), pl.size))
    if r.stderr or r.returncode:
        sys.exit(1)  # test zatrzymany na błędzie nie może udawać dobrego


if __name__ == "__main__":
    main()
