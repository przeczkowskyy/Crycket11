# -*- coding: utf-8 -*-
"""Rzeźby strzału MIDAS PAW z kostek: ogromna złota łapa (pieczęć), jej skorupy po obronie, monety z odciskiem łapy, złota murawa i promienie.
Barwy i kształt łapy te same co na banerze i ikonie (swiat/midas/ksztalt.py).
python -B modele/skille/midas.py              → zrodla/pojedynek/Ataki/midas/Dane{Pieczeci,Skorup,Monet,Trawy}.luau (nie DaneLapy: tak nazywa się moduł obrony fala, a skill i obrona leżą w grze w jednym folderze) i swiat/midas/ruch/bryly.json (dla symulacji w Blenderze)
python -B modele/skille/midas.py obejrzyj X.png

ŁAPA: zero modelu to środek piłki (piłka jest klejnotem w środku poduszki), −Z to strona, którą łapa uderza, Y w górę ku palcom, bok kostki 0,1. Obie strony są malowane tak samo,
bo kamera widzi raz jedną, raz drugą. Kości: Srodek (złota dłoń), Pod (rubinowa poduszka z otworem na piłkę), Korek (zatyka otwór, gdy piłki tam nie ma),
P1–P4 palce od lewej (−X), O1–O4 opuszki palców; dopisek S = ta część złota, która świeci (najwyżej jedna trzecia, zasada stylu MIX)."""
import json, math, os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [os.path.dirname(TU), os.path.join(KOR, "swiat", "midas")]
from woksele import KIER, Woksele, _hex, _rgb, ton as ciemniej  # noqa: E402
import ksztalt as K  # noqa: E402
CEL = os.path.join(KOR, "zrodla", "pojedynek", "Ataki", "midas")
RUCH = os.path.join(KOR, "swiat", "midas", "ruch")
Z, R = K.ZLOTO, K.RUBIN
JEDN, SRODEK = 14, -.30  # kostek na jednostkę łapy (szerokość łapy to ok. 2 jednostki); wysokość środka piłki w układzie ksztalt.py
DZIURA = .25  # promień otworu na piłkę


def los(*a):
    x = math.sin(sum((i + 1.37) * 127.1 * (q + .713) for i, q in enumerate(a))) * 43758.5453
    return x - math.floor(x)


class Zlepek(Woksele):
    """Kostki sąsiednich kości, które ruszają się razem, zakrywają się nawzajem (bez ścianek w środku). plaskie: kość ma tylko przód i tył."""
    def __init__(self, krok):
        super().__init__(krok, wierzch=-.4, spod=.4, brzeg=0)
        self.razem, self.plaskie, self.przelom = {}, set(), None

    def czworokaty(self, k):
        inne = set()
        for q in self.razem.get(k, ()):
            inne |= set(self.pola[q])
        if not inne and k not in self.plaskie:
            return super().czworokaty(k)
        pola, out = self.pola[k], []
        for d in KIER:
            if k in self.plaskie and not d[2]:
                continue
            os_ = next(i for i in range(3) if d[i]); a, b = [(1, 2), (2, 0), (0, 1)][os_]
            warstwy = {}
            for p, barwa in pola.items():
                q = (p[0] + d[0], p[1] + d[1], p[2] + d[2])
                if q in pola or q in inne:
                    continue
                t = 0 if k in self.neon else self.c_wierzch if d[1] > 0 else self.c_spod if d[1] < 0 else 0
                warstwy.setdefault(p[os_], {})[p[a], p[b]] = ciemniej(barwa, t)
            for w, pl in warstwy.items():
                reszta = set(pl)
                for s in sorted(pl, key=lambda q: (q[1], q[0])):
                    if s not in reszta:
                        continue
                    kol, x1, y1 = pl[s], s[0] + 1, s[1] + 1
                    while (x1, s[1]) in reszta and pl[x1, s[1]] == kol:
                        x1 += 1
                    while all((x, y1) in reszta and pl[x, y1] == kol for x in range(s[0], x1)):
                        y1 += 1
                    reszta -= {(x, y) for x in range(s[0], x1) for y in range(s[1], y1)}
                    g, rogi = w + (1 if d[os_] > 0 else 0), []
                    for u, v in ((s[0], s[1]), (x1, s[1]), (x1, y1), (s[0], y1)):
                        r = [0, 0, 0]; r[os_], r[a], r[b] = g, u, v
                        rogi.append(tuple(r))
                    out.append((rogi if d[os_] > 0 else rogi[::-1], d, kol))
        return out


# ------------------------------------------------------------------ ŁAPA
def mapa():
    """Kratki łapy → {(i, j): (kość, wysokość 0–1, ton przodu, ton tyłu)}; j rośnie w górę, (0, 0) to środek piłki."""
    n = 6  # próbek w kostce
    N = 19
    q = (np.arange(-N * n, N * n) + .5) / n / JEDN
    x, y = np.meshgrid(q, q); y = y + SRODEK
    # poduszka większa niż na banerze: w środku siedzi piłka, a rubin ma być widać dookoła niej
    K.PODUSZKA[:] = [(0, -.225, .300), (-.265, -.455, .235), (.265, -.455, .235), (0, -.49, .245)]
    K.DLON[:] = [(0, -.32, .84, .64), (-.46, -.48, .50, .48), (.46, -.48, .50, .48)]
    z, s = K.wysokosc(x, y)
    jasno = K.ton(z, x, y, 1 / n / JEDN, wys=.36)
    blok = lambda a: a.reshape(2 * N, n, 2 * N, n).mean((1, 3))
    Zb, cal, op, dl = blok(z), blok(s["calosc"]), blok(s["opuszki"]), blok(s["dlon"])
    J = blok(jasno); pal = np.stack([blok(p) for p in s["palce"]])
    kto = pal.argmin(0); ktora = s["ktora"][n // 2::n, n // 2::n]
    pola = {}
    for b in range(2 * N):
        for a in range(2 * N):
            if cal[b, a] > .004:
                continue
            i, j = a - N, b - N
            lustro = J[b, 2 * N - 1 - a]
            palec = pal[kto[b, a], b, a] < dl[b, a] - .02
            opuszka = op[b, a] < .006
            if opuszka:
                kosc = "Pod" if ktora[b, a] == 4 else "O%d" % (ktora[b, a] + 1)
            else:
                kosc = "P%d" % (kto[b, a] + 1) if palec else "Srodek"
            brzeg = cal[b, a] > -.045  # ciemny kontur z jednej kostki
            pola[i, j] = (kosc, float(Zb[b, a]), float(J[b, a]), float(lustro), bool(brzeg))
    return pola


# palce grubsze niż na banerze: w grze mają po 7–8 kostek szerokości i musi się zmieścić złoto dookoła opuszki
K.PALCE[:] = [(-.86, .225, .285, .365, 24), (-.315, .640, .305, .395, 7), (.315, .640, .305, .395, -7), (.86, .225, .285, .365, -24)]
K.OPUSZKI[:] = [(x, y - .03, .125, .185, k) for x, y, _, _, k in K.PALCE]
STAWY = {"P%d" % (i + 1): (x + .8 * ry * math.sin(math.radians(k)), y - .8 * ry * math.cos(math.radians(k)) - SRODEK) for i, (x, y, _, ry, k) in enumerate(K.PALCE)}
PROGI = (.94, .72, .50, .27, .05)


def barwa(j, opuszka, brzeg):  # jasność → "RRGGBB" i czy świeci
    """Nocą na boisku strona łapy zwrócona do kamery ma tylko fioletowe światło otoczenia i zwykłe złoto wychodzi brązowe. Dlatego świeci wszystko, na co pada światło z lewej u góry:
    błysk, jasne złoto i obwódka z tej strony (razem ok. 1/5 łapy); reszta zostaje zwykła i daje bryle kształt."""
    if opuszka:
        t = int(K.stopien(np.array(j), (.97, .88, .55, .30, .10)))
        return R[t], True
    if brzeg:
        return (Z[3], True) if j > .50 else (Z[4], False)
    t = min(4, int(K.stopien(np.array(j), PROGI)))
    return (Z[0], "FFD257", Z[2], Z[3], Z[4])[t], t < 2


def kostki_lapy():
    """→ {(x, y, z): (kość, barwa)} całej łapy w spoczynku"""
    out = {}
    for (i, j), (kosc, z, jt, jp, brzeg) in mapa().items():
        op = kosc[0] == "O" or kosc == "Pod"
        gr = 1 if brzeg else 1 + int(round(1.9 * z)) + (1 if op else 0)
        dziura = math.hypot(i + .5, j + .5) < DZIURA * JEDN
        if dziura and kosc != "Pod":
            kosc = "Pod"
        for s, jas in ((1, jt), (-1, jp)):  # tył (+Z) ogląda widz stojący za strzelcem, przód (−Z) bramkarz: światło z lewej u góry dla obu
            c, sw = barwa(jas, op or dziura, brzeg and not dziura)
            n = "Korek" if dziura else kosc if op or not sw else kosc + "S"
            for w in range(gr):
                zew = w == gr - 1
                b = c if zew else (R[3] if op or dziura else Z[4])
                out[i, j, w if s > 0 else -1 - w] = (n if zew or op or dziura else kosc, b)
    return out


def lapa():
    m = Zlepek(.1)
    sztuk = [("Srodek", "", (0, 0))] + [("P%d" % i, "Srodek", STAWY["P%d" % i]) for i in range(1, 5)]
    for n, r, s in sztuk:
        st = tuple(round(q * JEDN) * .1 for q in s) + (0.,)
        m.kosc(n, r, st).kosc(n + "S", n, st, neon=True)
        op = "Pod" if n == "Srodek" else "O" + n[1]
        m.kosc(op, n, st, neon=True)
        gr = [n, n + "S", op]
        if n == "Srodek":
            m.kosc("Korek", n, st, neon=True); gr.append("Korek")
        for g in gr:
            m.razem[g] = [] if g == op else [h for h in gr if h != g and not (h == "Korek")]  # opuszka jest zamknięta z boków, bo na niebie stoi chwilę bez złota; ścianki otworu mają być, bo korek znika
    m.razem["Korek"] = ["Pod"]
    for p, (n, b) in kostki_lapy().items():
        m.pola[n][p] = b
    return m


# ------------------------------------------------------------------ SKORUPY: ta sama łapa rozbita na kawałki (tylko obrona)
ILE_SKORUP = 26


def skorupy():
    kost = kostki_lapy()
    # ziarna: po dwa na palec, reszta na dłoni; losowo, ale z odstępem
    pkt = []
    for i in range(1, 5):
        c = [(a, b) for (a, b, z), (n, _) in kost.items() if n in ("P%d" % i, "P%dS" % i, "O%d" % i)]
        ys = sorted(c, key=lambda q: q[1]); pkt += [ys[len(ys) // 5], ys[len(ys) * 4 // 5]]
    reszta = sorted({(a, b) for (a, b, z), (n, _) in kost.items() if n[0] in "SK" or n == "Pod"})
    nr = 0
    while len(pkt) < ILE_SKORUP:
        kand = [reszta[int(los(nr, q) * len(reszta))] for q in range(14)]; nr += 1
        pkt.append(max(kand, key=lambda q: min(math.dist(q, p) for p in pkt)))
    czyje = {}
    for p in kost:
        szum = 1.1 * (los(p[0], p[1]) - .5)
        czyje[p] = min(range(len(pkt)), key=lambda i: math.dist(p[:2], pkt[i]) + szum * (1 if i % 2 else -1) + (0.9 if (p[2] >= 0) == (i % 3 == 0) else 0))
    m = Zlepek(.1)
    for i in range(len(pkt)):
        moje = [p for p, w in czyje.items() if w == i]
        s = tuple(round(sum(q[j] + .5 for q in moje) / len(moje)) * .1 for j in range(3))
        n = "S%d" % (i + 1)
        m.kosc(n, "", s)
        for p in moje:
            kosc, b = kost[p]
            # zgaszone złoto: o ton ciemniejsze, najjaśniejsze miejsca zostają
            m.pola[n][p] = b
            for d in KIER:
                q = (p[0] + d[0], p[1] + d[1], p[2] + d[2])
                if q in kost and czyje[q] != i:
                    m.sciany[n][p, d] = "F0A426" if los(*p) > .4 else "D67E12"  # przełom: lite złoto; brąz robił z tego stertę błota
    return m


# ------------------------------------------------------------------ MONETA
MONETA = ["...11111...",
          ".112222211.",
          ".122323221.",
          "12323232321",
          "12322222321",
          "12223332221",
          "12233333221",
          "12333333321",
          ".123323321.",
          ".112222211.",
          "...11111..."]


def moneta():
    m = Zlepek(.1)
    m.kosc("Moneta", "", (0, 0, 0))
    kol = {"1": Z[1], "2": Z[2], "3": "A24D0E"}  # jak monety w oczach kotka: jasne złoto i ciemna łapka
    for r, w in enumerate(MONETA):
        for c, q in enumerate(w):
            if q == ".":
                continue
            for z in (0, -1):
                m.pola["Moneta"][c - 5, 5 - r, z] = kol[q] if q != "1" else (Z[1] if (r + c < 11) == (z == 0) or r < 2 else Z[2])
    return m


# ------------------------------------------------------------------ ZŁOTA MURAWA
BOK = .3  # bok kostki trawy w studach; pole ma 2 × 2 kostki
KREGI = [.9, 2.1, 3.4, 4.8, 6.3, 7.8]


def pole(m, k, a, b, wys, z=1, blask=0.):  # jedno pole murawy: klocek o wysokości `wys` kostek, na niektórych złote źdźbła
    l = los(a, b, z)
    c = Z[1] if l < .22 + blask else Z[2] if l < .68 else Z[3]
    for x in (2 * a, 2 * a + 1):
        for y in (2 * b, 2 * b + 1):
            for h in range(wys):
                m.pola[k][x, h, y] = c if h == wys - 1 else Z[4]
    if los(a, b, z + 7) < .15:  # źdźbło: najwyżej dwie kostki, bo przy grzbiecie fali murawa rośnie i wyższe zasłaniały kotka
        x, y = 2 * a + int(2 * los(a, b, z + 8)), 2 * b + int(2 * los(a, b, z + 9))
        for h in range(wys, wys + 1 + int(1.6 * los(a, b, z + 10))):
            m.pola[k][x, h, y] = Z[1]
        m.pola[k][x, h, y] = Z[0]


def murawa():
    m = Zlepek(BOK)
    for i in range(len(KREGI) - 1):
        k = "Krag%d" % (i + 1); m.kosc(k, "", (0, 0, 0))
        n = int(KREGI[-1] / (2 * BOK)) + 2
        for a in range(-n, n):
            for b in range(-n, n):
                r = math.hypot(a + .5, b + .5) * 2 * BOK + .9 * (los(a, b, 3) - .5)
                if KREGI[i] <= r < KREGI[i + 1] and not (i == len(KREGI) - 2 and los(a, b, 4) < .34):
                    pole(m, k, a, b, 1 + int(2.2 * los(a, b, 5)), 1, .1 * (i == 0))
    for w in (1, 2):  # pas za piłką: −Z to kierunek lotu; w środku grzbiet, na brzegach poszarpany
        k = "Pas%d" % w; m.kosc(k, "", (0, 0, 0))
        for a in range(-6, 6):
            for b in range(-2, 2):
                u = abs(a + .5) / 6
                if los(a, b, 20 + w) < max(0, (u - .45) * 1.7):
                    continue
                pole(m, k, a, b, 1 + int(max(0, 2.6 * (1 - u) + 1.4 * (los(a, b, 30 + w) - .5))), 40 + w, .12 * (1 - u))
    return m


# ------------------------------------------------------------------ PROMIENIE za łapą
PROMIENI = 16


def promienie():  # → [(cztery rogi, barwa)]: każdy promień to pięć klocków, coraz szerszych, a na końcu rozsypuje się na trzy kostki
    out = []
    for i in range(PROMIENI):
        a = math.tau * i / PROMIENI; e, f = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        zl = i % 2 == 0; dl = 3.9 if zl else 3.15
        kol = ("FFD257", "FFB02A", "F0951A", "CF7212", "9A4A12") if zl else ("F23E70", "E0305F", "C4244F", "A01A42", "741236")

        def klocek(r0, r1, s0, s1, c):
            out.append(([(e[0] * r + f[0] * q, e[1] * r + f[1] * q) for r, q in ((r0, s0), (r1, s0), (r1, s1), (r0, s1))], c))
        r = 1.15
        for k in range(5):
            r1 = 1.15 + (dl - .55 - 1.15) * (k + 1) / 5; w = (.135 + .062 * k) * (1 if zl else .86)
            klocek(r, r1, -w, w, kol[k]); r = r1
        w = .20 if zl else .17  # kostki na końcu
        for q, dr, m in ((-.55, .10, 1), (.45, .22, .85), (-.05, .42, .6)):
            klocek(r + dr, r + dr + w * m, q * 2 * w - w * m / 2, q * 2 * w + w * m / 2, kol[4])
    return out


def promienie_plik(plik):
    lista = promienie(); barwy = sorted({c for _, c in lista}); v, q = [], []
    for z in (1, -1):  # przód i tył; współrzędne w setnych studa
        for r, c in lista:
            for x, y in (r if z > 0 else r[::-1]):
                v += [round(x * 100), round(y * 100), 0]
            q.append(barwy.index(c) + 1)
    tx = ["-- Wygenerowane przez modele/skille/midas.py (klocki). Trójkątów: %d. Nie poprawiaj ręcznie." % (2 * len(q)), "local D = {", "\tkrok = 0.15,",
          "\tbarwy = { %s }," % ", ".join('"%s"' % b for b in barwy), "\tsiatki = {",
          '\t\t{ kosc = "Promienie", neon = true, o = { 0,0,0 }, v = { %s }, q = { %s } },' % (",".join(map(str, v)), ",".join(map(str, q))), "\t},", "}",
          "for _, s in D.siatki do for i, x in s.v do s.v[i] = x * 10 end end -- współrzędne zapisane w setnych studa", "return D"]
    open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(tx) + "\n")
    print("DanePromieni: %d trójkątów" % (2 * len(q)))


# ------------------------------------------------------------------ podgląd z góry na bok: rzut z malowaniem od najdalszych
def widok(m, plik, kosci=None, ky=0., kx=0., px=9, tlo=(34, 14, 58), bez=()):
    from PIL import Image, ImageDraw
    cy, sy, cx, sx = math.cos(ky), math.sin(ky), math.cos(kx), math.sin(kx)
    def ob(p):
        x, y, z = p
        x, z = cy * x + sy * z, -sy * x + cy * z
        return x, cx * y - sx * z, sx * y + cx * z
    lista = []
    for k, _, _ in m.kosci:
        if (kosci and k not in kosci) or k in bez:
            continue
        for r, d, c in m.czworokaty(k):
            n = ob(d)
            if n[2] <= 0:
                continue
            q = [ob(p) for p in r]
            j = 1 if k in m.neon else .62 + .30 * max(0, n[1]) + .14 * max(0, n[2]) - .08 * max(0, n[0])
            lista.append((sum(p[2] for p in q) / 4, q, tuple(int(min(255, v * j)) for v in _rgb(c))))
    xs, ys = [p[0] for _, q, _ in lista for p in q], [p[1] for _, q, _ in lista for p in q]
    im = Image.new("RGB", (int((max(xs) - min(xs) + 2) * px), int((max(ys) - min(ys) + 2) * px)), tlo)
    dr = ImageDraw.Draw(im)
    for _, q, c in sorted(lista, key=lambda t: t[0]):
        dr.polygon([((p[0] - min(xs) + 1) * px, (max(ys) - p[1] + 1) * px) for p in q], fill=c)
    if plik:
        im.save(plik)
    return im


def main():
    if sys.argv[1:2] == ["obejrzyj"]:
        from PIL import Image, ImageDraw
        l, s, t, mo = lapa(), skorupy(), murawa(), moneta()
        pr = Image.new("RGB", (640, 640), (34, 14, 58)); dr = ImageDraw.Draw(pr)
        for r, c in promienie(): dr.polygon([(320 + 80 * x, 320 - 80 * y) for x, y in r], fill="#" + c)
        im = [widok(l, None, bez=("Korek",)), widok(l, None, ky=math.pi), widok(l, None, ky=.6, kx=.3), widok(s, None, ky=.5, kx=.2), widok(t, None, kosci=["Krag%d" % i for i in range(1, 6)], kx=.5, ky=.4, px=8), widok(t, None, kosci=["Pas1"], kx=.5, ky=.4, px=12), widok(mo, None, ky=.5, kx=.2, px=16), pr]
        W = max(im[0].width + im[1].width + im[2].width + im[3].width, im[4].width + im[5].width + im[6].width + im[7].width)
        A = Image.new("RGB", (W, max(q.height for q in im[:4]) + max(q.height for q in im[4:])), (34, 14, 58))
        for r in (0, 1):
            x = 0
            for q in im[4 * r:4 * r + 4]:
                A.paste(q, (x, r * max(e.height for e in im[:4]))); x += q.width
        A.save(sys.argv[2]); print(A.size)
        return
    import skrzydla  # zapis współrzędnych w kostkach (limit znaków w skrypcie)
    os.makedirs(RUCH, exist_ok=True)
    sk = skorupy()
    for x, n in ((lapa(), "DanePieczeci"), (sk, "DaneSkorup"), (moneta(), "DaneMonet"), (murawa(), "DaneTrawy")):
        plik = os.path.join(CEL, n + ".luau")
        tr = x.model("", plik=plik)
        tx = open(plik, encoding="utf-8").read().replace("modele/ (kostki, woksele.py)", "modele/skille/midas.py (kostki)", 1)
        open(plik, "w", encoding="utf-8", newline="\n").write(tx)
        zn = skrzydla.skroc(plik, int(round(x.krok * 1000)))
        print("%s: %d trójkątów, %d znaków | %s" % (n, tr, zn, ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci)))
    promienie_plik(os.path.join(CEL, "DanePromieni.luau"))
    json.dump({"krok": .1, "skorupy": [{"n": k, "staw": s, "pola": sorted(sk.pola[k])} for k, _, s in sk.kosci]}, open(os.path.join(RUCH, "bryly.json"), "w"))


if __name__ == "__main__":
    main()
