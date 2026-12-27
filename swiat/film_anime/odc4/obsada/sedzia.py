# -*- coding: utf-8 -*-
"""Strój sędziego dla szarego kota (A.kibic): nakładki o kościach nazwanych jak u kotka, więc same idą za ciałem. W scenie najprościej: k = A.sedzia({ … }) z ../aktorzy_obsada4.luau.txt.
koszulka_sedzia: czarna z białym kołnierzykiem, mankietami i kieszonką, z której wystaje żółta kartka. gwizdek_szyja: złoty gwizdek na białym sznurku. gwizdek_usta: ten sam gwizdek trzymany w pyszczku, bokiem do widza. kartka_sedzia: żółta kartka w prawej łapie, przy opuszczonej ręce wisi pod łapą, przy podniesionej stoi nad nią.
python -B swiat/film_anime/odc4/obsada/sedzia.py"""
from pomoc4 import *  # noqa: F401,F403
from koszulki import koszulka_na  # noqa: E402

CZERN, CZERN_C, BIALY, KART, KART_C, KART_J = "2B2840", "1B1829", "F8F6FF", "FFEA4A", "F2B428", "FFF7B0"
ZLOTO, ZLOTO_C, ZLOTO_J, DZIURA = "FFD84A", "D98A1E", "FFF2AE", "3A2A4A"
STROJ = dict(tlo=CZERN, bok=CZERN_C, lam=BIALY, cyfra=BIALY, cien=CZERN_C)
TULOW = [(16.4, 15.9, 13.7, 3.6), (22, 16.2, 13.9, 3.8), (33, 15.6, 13.4, 3.6)]


def koszulka_sedzia():
    m = Aktor(.05, wierzch=-.55, spod=.9, bok=.12)
    m.kosc("UpperTorso", "", (0, 1.0, 0)).kosc("LeftUpperArm", "UpperTorso", (-.86, 1.71, 0)).kosc("RightUpperArm", "UpperTorso", (.86, 1.71, 0))
    koszulka_na(m, "UpperTorso", TULOW, 16.4, 32.4, .5, barwy=STROJ, lamowka=.9, kolnierz=1.3)
    p = Plotno(.25, -14, 0, 18, 33)  # kieszonka po lewej ręce sędziego jest z prawej patrzącego; tu po prawej łapie, żeby nie zasłaniał jej gwizdek
    x, y = -8.6, 24.2
    p.maluj(KART_C, p.pas(y + 1.0, y + 4.9, x - 1.9, x + 1.9)).maluj(KART, p.pas(y + 1.0, y + 4.5, x - 1.9, x + 1.5))
    p.maluj(BIALY, p.wiel([(x - 3, y + 2.6), (x + 3, y + 2.6), (x + 3, y - 2.2), (x, y - 3.6), (x - 3, y - 2.2)])).maluj("3A3656", p.wiel([(x - 2.5, y + 1.7), (x + 2.5, y + 1.7), (x + 2.5, y - 1.9), (x, y - 3.0), (x - 2.5, y - 1.9)]))
    m.warstwa("UpperTorso@kieszen")
    m.naklej("UpperTorso@kieszen", p, 0, na="UpperTorso", odsun=.1)
    X = -18.2
    koszulka_na(m, "LeftUpperArm", [(27.0, 7.6, 7.4, 2.6, X, 0), (31.0, 8.0, 7.8, 2.8, X, 0), (35.6, 7.6, 7.4, 2.8, X, 0), (37.8, 5.0, 5.0, 2.0, X + .6, 0)], 27.4, 37.0, .85, barwy=STROJ, lamowka=1.6)
    for z in [z for z in list(m.w) if z.split("@")[0] == "LeftUpperArm"]:
        m.wiel[z.replace("Left", "Right")] = [([(-a, b, c) for a, b, c in q][::-1], (-n[0], n[1], n[2]), b_) for q, n, b_ in m.wiel[z]]
    return m


def gwizdek(m, k, x, y, z, kat, q=1.55):
    """klasyczny gwizdek bokiem do widza (−Z): ustnik zaczyna się w (x, y) i idzie pod kątem kat (stopnie, 0 = +X, −90 = w dół), na końcu okrągła komora"""
    c, d = math.cos(math.radians(kat)), math.sin(math.radians(kat))
    zn = 1 if c <= 0 else -1  # komora wisi po dolnej stronie ustnika
    o = lambda u, v: (x + (u * c - zn * v * d) * q, y + (u * d + zn * v * c) * q)
    g = lambda z0, z1: (z - z0 * q, z + z1 * q)
    m.plyta(k, ZLOTO, [o(0, -.8), o(3.4, -.8), o(3.4, .8), o(0, .8)][::zn], *g(.75, .75), brzeg=ZLOTO_C)
    s = o(3.4, -.95)
    kolo = lambda r: [(s[0] + r * q * math.cos(math.tau * (i + .5) / 14), s[1] + r * q * math.sin(math.tau * (i + .5) / 14)) for i in range(14)]
    m.plyta(k, ZLOTO, kolo(1.95), *g(1.0, 1.0), brzeg=ZLOTO_C)
    m.plyta(k, ZLOTO_J, kolo(1.2), *g(1.12, -.9))
    m.plyta(k, ZLOTO_C, kolo(.6), *g(1.2, -.9))
    m.plyta(k, DZIURA, [o(1.5, -.1), o(2.3, -.1), o(2.3, .85), o(1.5, .85)][::zn], *g(.85, -.6))


def gwizdek_usta():
    m = Aktor(.05, wierzch=-.4, spod=.8, bok=.12).kosc("Head", "", (0, 1.85, 0))
    gwizdek(m, "Head", .4, 45.6, -17.2, 180 + 24)
    return m


def gwizdek_szyja():
    m = Aktor(.05, wierzch=-.4, spod=.8, bok=.12).kosc("UpperTorso", "", (0, 1.0, 0))
    for s in (-1, 1):
        m.rura("UpperTorso", BIALY, [(s * 7.6, 33.0, -13.4), (s * 6.0, 30.6, -14.6), (s * 3.0, 28.0, -14.9), (s * .3, 26.4, -15.2)], .5, boki=6)
    m.rura("UpperTorso", ZLOTO_C, [(.9 * math.cos(math.tau * i / 8), 25.8 + .9 * math.sin(math.tau * i / 8), -15.4) for i in range(8)], .3, zamknij=True, gora=(0, 0, 1))
    gwizdek(m, "UpperTorso", 0, 25.2, -16.2, -82)
    return m


def kartka_sedzia():
    m = Aktor(.05, wierzch=-.3, spod=.5, bok=.1).kosc("RightHand", "", (.86, 1.07, 0))
    x, y0, y1, w, r = 17.2, 2.4, 15.4, 4.5, 1.0
    obrys = [(x - w + r, y0), (x + w - r, y0), (x + w, y0 + r), (x + w, y1 - r), (x + w - r, y1), (x - w + r, y1), (x - w, y1 - r), (x - w, y0 + r)]
    m.plyta("RightHand", KART, obrys, -1.6, -1.0, brzeg=KART_C)
    for z in (-1.64, -.96):
        m.wielokat("RightHand", [(x - w + 1.2, y0 + 1.2, z), (x - w + 2.4, y0 + 1.2, z), (x - w + 2.4, y1 - 1.2, z), (x - w + 1.2, y1 - 1.2, z)], KART_J, (0, 0, -1 if z < -1.3 else 1))
    return m


if __name__ == "__main__":
    for f in (koszulka_sedzia, gwizdek_usta, gwizdek_szyja, kartka_sedzia):
        zapisz4(f(), f.__name__, kod="sedzia")
