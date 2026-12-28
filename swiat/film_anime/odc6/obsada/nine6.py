# -*- coding: utf-8 -*-
"""kal_nine: młody Nine, kapitan młodzików mistrzów. Ten sam granat, fiolet i złoto co dorosły (../../odc3/obsada/dziewiatka.py), ale dopiero trzy ogony, wielka głowa, biały strój, muszka i korona trochę za duża, na bakier.
Czubek głowy na 2,8 studa, uszy na 3,4. Kości jak u dziewiątki, więc działają te same pozy, A.ogony i rP, rL w roli; ogony nazywają się Ogon4, Ogon5, Ogon6 (środkowe z dziewięciu), każdy a–c po 0,8 studa.
Miny: jak u dziewiątki (zwykla, usmiech, w_dol, w_gore, w_lewo, w_prawo, powazna, zdziwiona, lagodna, pol, zamkniete, wzruszona, wstyd_lewo, wstyd_prawo) i fuj (jedno oko przymknięte, brwi w górę: błoto)."""
from pomoc6 import *  # noqa: F401,F403
import dziewiatka as D  # noqa: E402
import dziewiatka4 as D4  # noqa: E402

K, DY, POW = .1, -28.0, 1.22
G = [(q[0] + DY,) + tuple(q[1:]) for q in D.GLOWA]
P = [(q[0] + DY,) + tuple(q[1:]) for q in D.PYSZCZEK]


def oczy6(n):
    """oczy dorosłego powiększone wokół środka twarzy: dziecięce"""
    p = Plotno(.125, -9, 9, 44.5, 58)
    if n == "fuj":
        q = Plotno(.125, -9, 9, 44.5, 58)
        D.oczy(p, "zdziwiona"), D.oczy(q, "pol")
        a = p.a.copy()
        for i, b in enumerate(q.barwy):  # prawa strona kadru: oko przymknięte
            if b and b not in p.barwy:
                p.barwy.append(b)
        t = np.array([0 if b is None else p.barwy.index(b) for b in q.barwy])
        p.a = np.where(p.X > 0, t[q.a], a)
    elif n in D4.MINY_4:
        D4.oczy4(p, n)
    else:
        D.oczy(p, n)
    p.x0, p.y1, p.px = p.x0 * POW, D.OY + DY - .1 + (p.y1 - D.OY) * POW, p.px * POW
    return p


def ogon(m, i, st):
    x0, z0, y0, d = (i - 5) * 1.0, 2.8 + .4 * (i % 2), 8.8, 8.0
    for j, l in enumerate("abc"):
        m.kosc("Ogon%d%s" % (i, l), "Ogony" if not j else "Ogon%d%s" % (i, "abc"[j - 1]), st(x0, y0 + d * j, z0))
    czesci = ([(-.8, .7), (2, 1.3), (5, 2.0), (d + .5, 2.9)], [(-.5, 2.7), (2, 3.2), (5.4, 3.8), (d + .4, 4.0)], [(-.5, 3.8), (1.8, 4.0), (3.8, 3.5), (6.0, 2.2), (7.6, .9), (d + .4, .08)])
    for j, pk in enumerate(czesci):
        k, B = "Ogon%d%s" % (i, "abc"[j]), y0 + d * j

        def barwa(x, y, z, j=j, B=B):
            q = y - B + .8 * abs(((x - x0) * .9) % 2 - 1)
            if j == 0:
                return D.GRANAT if q < 6.0 else D.FIOLET_C
            if j == 1:
                return D.FIOLET if q < 5.4 else D.ZLOTO_C
            return D.ZLOTO if q < 4.4 else D.ZLOTO_B
        m.sciete(k, barwa, [(B + h, r, r * .8, r * .42, x0, z0) for h, r in pk], px=.5, wieka="d" if j else "")


def korona(m, y0, R):
    N = 12
    pk = lambda r, i, h: np.array([r * math.sin(math.tau * i / N), y0 + h, -r * math.cos(math.tau * i / N)])
    for i in range(N):
        j = i + 1
        sr = np.array([math.sin(math.tau * (i + .5) / N), 0, -math.cos(math.tau * (i + .5) / N)])
        for r, zn, b in ((R, 1, D.ZLOTO), (R - .55, -1, D.ZLOTO_C)):
            m.sciana("Korona", [pk(r, i, -.9), pk(r, j, -.9), pk(r * 1.05, j, .8), pk(r * 1.05, i, .8)], b, n=zn * sr)
            g = i if i % 2 == 0 else j
            m.sciana("Korona", [pk(r * 1.05, i, .8), pk(r * 1.05, j, .8), pk(r * 1.16, g, 3.0 if g % 6 else 3.8)], D.ZLOTO_J if zn > 0 else b, n=zn * sr)
        m.sciana("Korona", [pk(R, i, -.9), pk(R, j, -.9), pk(R - .55, j, -.9), pk(R - .55, i, -.9)], D.ZLOTO_C, n=(0, -1, 0))


def nine():
    m = Aktor(K, wierzch=-.5, spod=.8, bok=.14)
    st = lambda x, y, z: (x * K, y * K, z * K)
    KL = cialko(m, st, D.KURT, D.ZLOTO, D.KURT, D.ZLOTO, D.GRANAT, krawat=(D.FIOLET_J, D.FIOLET_C))
    m.kosc("Szczeka", "Glowa", st(0, 45.4 + DY, -4.6)).kosc("UszL", "Glowa", st(-4.6, 53.8 + DY, .4)).kosc("UszP", "Glowa", st(4.6, 53.8 + DY, .4)).kosc("Korona", "Glowa", st(0, 31.4, 0))
    m.kosc("Ogony", "Tulow", st(0, 8.8, 2.6))
    for i in (4, 5, 6):
        ogon(m, i, st)

    def glowa(x, y, z):
        ax, y = abs(x), y - DY
        if z < -2 and y < 47.6 + max(0, ax - 2.4) * .55 and y > 42:
            return D.BIALY if ax < 3.0 + (y - 44) * .1 or y < 45 else D.ZLOTO
        return D.GRANAT
    m.sciete("Glowa", glowa, G)
    m.warstwa("Glowa@pysk")
    m.sciete("Glowa@pysk", lambda x, y, z: D.USTA if y < 45.75 + DY else D.BIALY, [(a, b * .9, c * .85, d, e, f + .6) for a, b, c, d, e, f in P])
    kulka(m, "Glowa@pysk", D.OKO, (0, 47.0 + DY, -10.5), .85, boki=8, pas=3, splaszcz=.8)
    m.sciete("Szczeka", lambda x, y, z: D.USTA if y > 45.45 + DY else D.BIALY_C, [(43.9 + DY, 1.0, 2.2, .7, 0, -6.6), (44.6 + DY, 1.7, 3.0, 1.1, 0, -6.8), (45.5 + DY, 2.0, 3.2, 1.2, 0, -6.9)])
    for s in (-1, 1):
        for (y, z, dl, op), b in (((46.6, -1.2, 4.2, -1.4), D.ZLOTO), ((48.6, .2, 3.8, -.2), D.GRANAT)):
            y += DY
            m.rura("Glowa", b, [(s * 5.4, y, z), (s * (6.6 + dl * .5), y + op * .4, z + .4), (s * (6.6 + dl), y + op, z + 1.0)], [(1.7, 1.3), (1.2, .9), (.08, .08)], ksztalt=KS, gora=(0, 1, 0))
    for s, k in ((-1, "UszL"), (1, "UszP")):  # uszy jak u dziecka: szersze i większe
        x = s * 4.7
        m.sciete(k, lambda x, y, z: D.ZLOTO if y > 60.6 + DY else D.GRANAT, [(52.4 + DY, 2.9, 1.6, .9, x, .5), (55.6 + DY, 2.9, 1.5, .9, x + s * .4, .5), (60.0 + DY, 1.5, .9, .5, x + s * 1.2, .5), (63.4 + DY, .15, .15, .05, x + s * 1.7, .5)])
        m.wielokat(k, [(x - 1.6 + s * .2, 54.4 + DY, -1.15), (x + 1.6 + s * .2, 54.4 + DY, -1.15), (x + s * 1.2, 59.8 + DY, -.5)], D.ZLOTO, (0, .1, -1))
    korona(m, 31.4, 3.3)
    m.obroc("Korona", (4, 0, 15), (0, 31.4, 0))
    cyfra_na(m, "Klatka", KL, "9", 0, 11.2, .42, D.ZLOTO)
    cyfra_na(m, "Klatka", KL, "9", 0, 12.2, .58, D.ZLOTO, tyl=True)
    for n in D.MINY + D4.MINY_4 + ("fuj",):
        m.kosc("Mina_" + n, "Glowa", st(0, D.OY + DY, -5.9), stale=True)
        m.naklej("Mina_" + n, oczy6(n), -5.9, na="Glowa", odsun=.12)
    return m


if __name__ == "__main__":
    zapisz6(nine(), "kal_nine", wys=3.0, kod="nine6")
