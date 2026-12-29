# -*- coding: utf-8 -*-
"""Red Thread: zbliżenie oczu przez cały ekran. Jedna twarz z dwóch połówek: z lewej jasny kotek z bursztynowym okiem, z prawej czarny brat z okiem z lodu, między nimi ukośna nitka.
python -B modele/skille/bracia_oczy.py [katalog strzału] [--podglad plik.png]   → zrodla/pojedynek/Ataki/bracia/DaneOczu.luau
Rysunek powstaje osiem razy większy, a potem każdy piksel bierze barwę, której jest w nim najwięcej. Źrenice są osobno, bo się zwężają. Siatki robi z tego Oczy.luau (L.plaskorzezba)."""
import math, os, sys
from collections import Counter
from PIL import Image, ImageDraw

C11 = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
CEL = next((a for a in sys.argv[1:] if not a.startswith("--") and not a.endswith(".png")), os.path.join(C11, "zrodla", "pojedynek", "Ataki", "bracia"))
W, H, G = 80, 46, 8  # połówka w pikselach i gęstość rysunku
SKOS = 7  # o tyle pikseli nitka odchyla się od pionu na górze (w prawo) i na dole (w lewo)
OKO = (-37, -2)  # środek tęczówki lewej połówki (x od środka ekranu, y w górę); prawa to lustro
R_TECZ = 16.5
BARWY = {  # klucz → barwa; litery wspólne dla obu połówek, więc rysunek jest jeden, a palety dwie
    "rudy": {"f": "E4E6F0", "c": "B9BDD2", "p": "2E2F3C", "k": "08080E", "o": "08080E", "b": "1C1D28", "1": "7A3204", "2": "E07A0C", "3": "FFAE2A", "4": "FFE08A", "w": "FFFFFF", "r": "F04850", "s": "EEA8AE", "l": "FFFFFF"},
    "czarny": {"f": "12121A", "c": "0A0A10", "p": "2C2D3C", "k": "050508", "o": "E6E8F4", "b": "C9CCE0", "1": "0A2A6C", "2": "1E7FDC", "3": "63C8FF", "4": "D4F6FF", "w": "FFFFFF", "r": "B4142C", "s": "4E0C1C", "l": "5A5C74"},
}


def krzywa(p, n=24):  # Catmull-Rom przez punkty
    w, q = [], [p[0], *p, p[-1]]
    for i in range(1, len(q) - 2):
        for j in range(n):
            t = j / n
            w.append(tuple(.5 * (2 * q[i][k] + (q[i + 1][k] - q[i - 1][k]) * t + (2 * q[i - 1][k] - 5 * q[i][k] + 4 * q[i + 1][k] - q[i + 2][k]) * t * t + (3 * q[i][k] - q[i - 1][k] - 3 * q[i + 1][k] + q[i + 2][k]) * t ** 3) for k in (0, 1)))
    return w + [p[-1]]


def rysuj(kto):
    im = Image.new("RGB", (W * G, H * G), "#" + BARWY[kto]["f"])
    d = ImageDraw.Draw(im)
    b = {k: "#" + v for k, v in BARWY[kto].items()}
    X = lambda p: ((p[0] + W) * G, (H / 2 - p[1]) * G)
    wiel = lambda p, k: d.polygon([X(q) for q in p], fill=b[k])
    def kolo(s, r, k, ry=None): d.ellipse([*X((s[0] - r, s[1] + (ry or r))), *X((s[0] + r, s[1] - (ry or r)))], fill=b[k])
    def pedzel(p, g0, g1, k):  # pociągnięcie pędzla: grubość od g0 przez pełną w środku do g1
        q = krzywa(p)
        for i, a in enumerate(q):
            u = i / (len(q) - 1)
            kolo(a, .5 * (g0 + (g1 - g0) * u) * (.35 + .65 * math.sin(math.pi * min(1, .12 + u * .88)) ** .6), k)
    # futro: cień pod brwią i na policzku, pręgi od skroni i na czole
    wiel(krzywa([(-W, 12), (-60, 15), (-30, 9), (-8, -2), (-10, -12), (-24, -20), (-W, -16)]), "c")
    wiel([(-W, -23), (-W, -19), (-50, -21), (-20, -23)], "c")
    for p, g in (([(-W - 2, 3), (-72, 1), (-63, 2)], 5), ([(-W - 2, -8), (-70, -10), (-60, -9)], 5), ([(-W - 2, -19), (-66, -19), (-55, -16)], 4.5), ([(-7, 25), (-9, 17), (-14, 11)], 5), ([(-23, 25), (-25, 20), (-31, 16)], 5), ([(-41, 25), (-45, 21), (-52, 19)], 4)):
        pedzel(p, g, 1.0, "p")
    # oko: ciemna oprawa, tęczówka z trzech pasów, u góry cień powieki
    gora = krzywa([(-62, 8.5), (-50, 12.5), (-34, 9.5), (-20, 2.5), (-11, -6.5)])
    dol = krzywa([(-11, -6.5), (-19, -14.5), (-34, -18.5), (-50, -13.5), (-60, -2), (-62, 8.5)])
    oko = gora + dol
    wiel([(x + (1.6 if x > -36 else -1.8), y + (1.6 if i < len(gora) else -1.8)) for i, (x, y) in enumerate(oko)], "o")  # u czarnego biały obrys oka
    wiel(oko, "k")
    maska = Image.new("L", im.size, 0)
    ImageDraw.Draw(maska).polygon([X(q) for q in [(x, y - 1.5) for x, y in gora] + [(x, y + 1.0) for x, y in dol]], fill=255)
    pod = im.copy()
    for r, k, dy in ((R_TECZ, "1", 0), (R_TECZ - 1.6, "2", -.8), (R_TECZ - 4.6, "3", -2.6), (R_TECZ - 8.4, "4", -6.4)):
        kolo((OKO[0], OKO[1] + dy), r, k)
    for i in range(16):  # promienie w tęczówce
        a = math.tau * i / 16 + .1
        c, s = math.cos(a), math.sin(a)
        wiel([(OKO[0] + c * 6 - s * .5, OKO[1] + s * 6 + c * .5), (OKO[0] + c * 6 + s * .5, OKO[1] + s * 6 - c * .5), (OKO[0] + c * 13.6, OKO[1] + s * 13.6)], "4" if s < .3 else "2")
    wiel([(x, y + 3) for x, y in gora] + [(x, y - 5.0) for x, y in reversed(gora)], "1")  # cień powieki na tęczówce
    im = Image.composite(im, pod, maska)
    d = ImageDraw.Draw(im)
    def wiel(p, k): d.polygon([X(q) for q in p], fill=b[k])
    def kolo(s, r, k, ry=None): d.ellipse([*X((s[0] - r, s[1] + (ry or r))), *X((s[0] + r, s[1] - (ry or r)))], fill=b[k])
    kolo((OKO[0] - 8.5, OKO[1] + 6.6), 3.6, "w", 3.2)
    kolo((OKO[0] + 8.0, OKO[1] - 8.6), 2.0, "w")
    # gruba górna powieka z rzęsą i brew
    pedzel([(-69, 12.5), (-61, 11.5), (-49, 14.5), (-33, 11.5), (-19, 4.2), (-9.5, -7.5)], 5.5, 3.2, "o")
    pedzel([(-68, 11.2), (-60, 10.4), (-49, 13.2), (-33, 10.4), (-19.5, 3.0), (-10.5, -7.5)], 4.6, 2.6, "k")
    pedzel([(-64, 21), (-46, 23.5), (-27, 18), (-10, 7.5)], 3.4, 6.6, "b")
    return im


def polowka(kto):
    """wiersze pikseli od zewnątrz do środka. Nitka jest ukośna, więc u góry jasna połówka zachodzi za środek ekranu, a ciemna się cofa. Futro przy nitce ma jej światło"""
    im, odw = rysuj(kto).load(), {}
    for k, v in BARWY[kto].items():
        odw.setdefault(tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)), k)
    w = []
    for y in range(H):
        gr = SKOS * (H / 2 - y - .5) / (H / 2) * (-1 if kto == "rudy" else 1)  # gdzie w tym wierszu leży nitka, licząc od środka na zewnątrz
        rz = ""
        for x in range(W + SKOS + 1):
            od = W - x - .5 - gr
            if od < 0:
                rz += "."
                continue
            k = "f"
            if x < W:
                c = Counter(im[x * G + a, y * G + c] for a in range(0, G, 2) for c in range(0, G, 2))
                k = odw[c.most_common(1)[0][0]]
            if k in "fcp" and od < 6.5:
                k = "r" if od < 3 else "s" if od < 5 or y % 3 == 0 else k
            rz += k
        w.append(rz)
    return w


def main():
    n = W + SKOS + 1
    zapis = {kto: polowka(kto) for kto in ("rudy", "czarny")}
    r, cz = zapis["rudy"], zapis["czarny"]
    klucze = sorted(set("".join(r + cz)) - {"."})
    wy = ["-- Wygenerowane przez modele/skille/bracia_oczy.py. Nie poprawiaj ręcznie.",
          "-- Dwie połówki jednej twarzy: wiersze pikseli z góry na dół, litera to barwa z `barwy`, kropka to puste pole. Kolumna 1 leży najdalej od środka ekranu, środek wypada po kolumnie `sr`.",
          "return {", "\tnx = %d, ny = %d, sr = %d, skos = %d, oko = { %g, %g }, r = %g," % (n, H, W, SKOS, -OKO[0], OKO[1], R_TECZ), "\tbarwy = {"]
    for kto in ("rudy", "czarny"):
        wy.append("\t\t%s = { %s }," % (kto, ", ".join('["%s"] = "%s"' % (k, BARWY[kto][k]) for k in klucze)))
    wy.append("\t},")
    for kto in ("rudy", "czarny"):
        wy.append("\t%s = {" % kto)
        wy += ['\t\t"%s",' % q for q in zapis[kto]]
        wy.append("\t},")
    wy.append("}")
    open(os.path.join(CEL, "DaneOczu.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(wy) + "\n")
    print("DaneOczu", n, "x", H, "barw", len(klucze))
    if "--podglad" in sys.argv:
        S = 8
        im = Image.new("RGB", (2 * W * S, 74 * S), (0, 0, 0))
        d = ImageDraw.Draw(im)
        for kto, zn in (("rudy", -1), ("czarny", 1)):
            for y, rz in enumerate(zapis[kto]):
                for x, k in enumerate(rz):
                    if k != ".":
                        od = W - x - 1
                        a = (W + zn * od - (1 if zn < 0 else 0)) * S
                        d.rectangle([a, (14 + y) * S, a + S - 1, (15 + y) * S - 1], fill="#" + BARWY[kto][k])
            cx, cy = (W + zn * -OKO[0]) * S, (14 + H / 2 - OKO[1]) * S
            d.ellipse([cx - 2.6 * S, cy - 9.5 * S, cx + 2.6 * S, cy + 9.5 * S], fill=(4, 4, 8))
        d.line([(W + SKOS) * S, 14 * S, (W - SKOS) * S, 60 * S], fill=(255, 60, 60), width=10)
        im.save(sys.argv[sys.argv.index("--podglad") + 1])


if __name__ == "__main__":
    main()
